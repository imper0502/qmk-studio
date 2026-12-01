<#
.SYNOPSIS
    Verify commits (or git ranges) in isolated Docker volumes and temp exports.
.EXAMPLE
    .\scripts\verify-commits.ps1 -All
.EXAMPLE
    .\scripts\verify-commits.ps1 ba08130 81fb547 9bd1450 0a7b7cf 55cadc6
.EXAMPLE
    .\scripts\verify-commits.ps1 0a7b7cf..1075814 -MaxParallel 4
#>
[CmdletBinding()]
param(
    [switch]$All,

    [Parameter(Position = 0, ValueFromRemainingArguments = $true)]
    [string[]]$Commits = @(),

    [string]$BaseVolume = "qmk_firmware_dir",
    [string]$Image = "qmkfm/qmk_cli:latest",
    [int]$MaxParallel = 3
)

$ErrorActionPreference = "Stop"

if ($MaxParallel -lt 1) {
    throw "MaxParallel must be >= 1."
}

$repoRoot = (git rev-parse --show-toplevel).Trim()
if ($LASTEXITCODE -ne 0 -or -not $repoRoot) {
    throw "Must be run inside a git repository."
}

# Handle --all passed as positional argument as well as -All switch.
$useAll = [bool]$All
$filteredSpecs = New-Object System.Collections.Generic.List[string]
foreach ($spec in $Commits) {
    if ($spec -eq "--all") {
        $useAll = $true
    } elseif (-not [string]::IsNullOrWhiteSpace($spec)) {
        $filteredSpecs.Add($spec)
    }
}

if (-not $useAll -and $filteredSpecs.Count -eq 0) {
    throw "Specify commits/ranges or pass -All / --all."
}

# Expand commit list in chronological order.
$resolvedCommits = New-Object System.Collections.Generic.List[string]
if ($useAll) {
    $allList = @(git -C $repoRoot rev-list --reverse HEAD)
    if ($LASTEXITCODE -ne 0) { throw "Failed to list commits on HEAD." }
    foreach ($h in $allList) {
        $short = (git -C $repoRoot rev-parse --short $h).Trim()
        if (-not $resolvedCommits.Contains($short)) { $resolvedCommits.Add($short) }
    }
}
foreach ($spec in $filteredSpecs) {
    if ($spec -match '\.\.') {
        $rangeList = @(git -C $repoRoot rev-list --reverse $spec)
        if ($LASTEXITCODE -ne 0) { throw "Invalid commit range: $spec" }
        foreach ($h in $rangeList) {
            $short = (git -C $repoRoot rev-parse --short $h).Trim()
            if (-not $resolvedCommits.Contains($short)) { $resolvedCommits.Add($short) }
        }
    } else {
        $short = (git -C $repoRoot rev-parse --short $spec).Trim()
        if ($LASTEXITCODE -ne 0) { throw "Invalid commit: $spec" }
        if (-not $resolvedCommits.Contains($short)) { $resolvedCommits.Add($short) }
    }
}

if ($resolvedCommits.Count -eq 0) {
    throw "No commits to verify."
}

# Validate base volume contains qmk_firmware and measure its size for disk space check.
$prevEap = $ErrorActionPreference
$ErrorActionPreference = "Continue"
$volProbe = & docker run --rm -v "${BaseVolume}:/src:ro" $Image sh -c "test -f /src/Makefile && test -d /src/lib/python/qmk/cli && du -sk /src | cut -f1" 2>&1
$probeCode = $LASTEXITCODE
$ErrorActionPreference = $prevEap
$sizeKbText = ($volProbe | Select-Object -Last 1).ToString().Trim()
$sizeKb = 0L
if ($probeCode -ne 0 -or -not [int64]::TryParse($sizeKbText, [ref]$sizeKb)) {
    throw "Base volume '$BaseVolume' does not contain a valid qmk_firmware tree: $($volProbe -join ' ')"
}

$volBytes = $sizeKb * 1024L
$systemTemp = [System.IO.Path]::GetTempPath().TrimEnd('\')
$driveRoot = [System.IO.Path]::GetPathRoot($systemTemp).Substring(0, 2)
$freeBytes = [System.IO.DriveInfo]::new($driveRoot).AvailableFreeSpace
$requiredBytes = $volBytes * $MaxParallel

if ($freeBytes -lt $volBytes) {
    $volGiB = [math]::Round($volBytes / 1GB, 2)
    $freeGiB = [math]::Round($freeBytes / 1GB, 2)
    throw "Insufficient disk space on $driveRoot ($freeGiB GiB free, need at least $volGiB GiB for 1 volume copy)."
}
if ($freeBytes -lt $requiredBytes) {
    $newMax = [math]::Max(1, [int][math]::Floor($freeBytes / $volBytes))
    $volGiB = [math]::Round($volBytes / 1GB, 2)
    $freeGiB = [math]::Round($freeBytes / 1GB, 2)
    $reqGiB = [math]::Round($requiredBytes / 1GB, 2)
    Write-Warning ("Insufficient disk space on {0} ({1} GiB free < {2} GiB for {3} x {4} GiB copies); lowering MaxParallel to {5}." -f $driveRoot, $freeGiB, $reqGiB, $MaxParallel, $volGiB, $newMax)
    $MaxParallel = $newMax
}

$stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
$runId = "{0}-{1}" -f (Get-Date -Format "yyyyMMddHHmmss"), $PID
$tempRoot = Join-Path $systemTemp ("qmk-verify-" + $runId)
$createdVolumes = New-Object System.Collections.Generic.List[string]

function Export-CommitTree {
    param([string]$Commit, [string]$DestDir)

    New-Item -ItemType Directory -Force -Path $DestDir | Out-Null
    $tarFile = Join-Path $tempRoot ($Commit + ".tar")
    # Write tar to file instead of piping (PowerShell 5.1 corrupts binary pipeline streams).
    git -C $repoRoot archive --format=tar -o $tarFile $Commit
    if ($LASTEXITCODE -ne 0) { throw "git archive failed for $Commit" }
    tar.exe -xf $tarFile -C $DestDir
    if ($LASTEXITCODE -ne 0) { throw "tar extract failed for $Commit" }
    Remove-Item -LiteralPath $tarFile -Force

    # Export any 160000 submodules matching the commit's recorded gitlink.
    $treeLines = @(git -C $repoRoot ls-tree -r $Commit | Where-Object { $_ -match '^160000\s+commit\s+([0-9a-f]+)\t(.+)$' })
    foreach ($line in $treeLines) {
        if ($line -match '^160000\s+commit\s+([0-9a-f]+)\t(.+)$') {
            $expectedHash = $Matches[1]
            $subPath = $Matches[2]
            $subDir = Join-Path $repoRoot $subPath
            $actualHash = (git -C $subDir rev-parse HEAD).Trim()
            if ($actualHash -ne $expectedHash) {
                throw "Submodule $subPath HEAD ($actualHash) differs from $Commit gitlink ($expectedHash)"
            }
            $destSub = Join-Path $DestDir $subPath
            New-Item -ItemType Directory -Force -Path $destSub | Out-Null
            $subTar = Join-Path $tempRoot ("{0}-{1}.tar" -f $Commit, ($subPath -replace '[\\/]', '_'))
            git -C $subDir archive --format=tar -o $subTar HEAD
            if ($LASTEXITCODE -ne 0) { throw "git archive failed for submodule $subPath" }
            tar.exe -xf $subTar -C $destSub
            if ($LASTEXITCODE -ne 0) { throw "tar extract failed for submodule $subPath" }
            Remove-Item -LiteralPath $subTar -Force
        }
    }

    git -C $DestDir init -q
    git -C $DestDir config user.email "verify@local"
    git -C $DestDir config user.name "verify"
    git -C $DestDir add -A
    git -C $DestDir commit -q -m "verify $Commit"
    if ($LASTEXITCODE -ne 0) { throw "git commit in exported $DestDir failed" }
}

$plan = New-Object System.Collections.Generic.List[hashtable]
$seenTrees = @{}

try {
    New-Item -ItemType Directory -Force -Path $tempRoot | Out-Null

    foreach ($c in $resolvedCommits) {
        $subject = (git -C $repoRoot log -1 --format=%s $c).Trim()
        $tree = (git -C $repoRoot rev-parse "$c^{tree}").Trim()

        if ($seenTrees.ContainsKey($tree)) {
            $plan.Add(@{
                Commit = $c; Subject = $subject; Tree = $tree;
                Mode = "Reuse"; ReuseOf = $seenTrees[$tree]
            })
            continue
        }

        $hasTests = [bool](git -C $repoRoot ls-tree --name-only $c tests/imper0502)
        $hasQmkJson = [bool](git -C $repoRoot ls-tree --name-only $c qmk.json)
        $hasDraw = [bool](git -C $repoRoot ls-tree --name-only $c draw) -and [bool](git -C $repoRoot ls-tree --name-only $c layouts/split_4x6_3)

        if (-not $hasTests -and -not $hasQmkJson -and -not $hasDraw) {
            $seenTrees[$tree] = $c
            $plan.Add(@{
                Commit = $c; Subject = $subject; Tree = $tree;
                Mode = "NoTarget"
            })
            continue
        }

        $exportDir = Join-Path $tempRoot $c
        Export-CommitTree -Commit $c -DestDir $exportDir
        $volName = "qmk_verify_{0}_{1}" -f $runId, $c
        $createdVolumes.Add($volName)
        $seenTrees[$tree] = $c

        $plan.Add(@{
            Commit = $c; Subject = $subject; Tree = $tree;
            Mode = "Run"; ExportDir = $exportDir; Volume = $volName;
            HasTests = $hasTests; HasQmkJson = $hasQmkJson; HasDraw = $hasDraw
        })
    }

    $runItems = @($plan | Where-Object { $_.Mode -eq "Run" })
    $jobs = @{}
    $results = @{}
    $queue = New-Object System.Collections.Queue
    foreach ($item in $runItems) { $queue.Enqueue($item) }

    $worker = {
        param($item, $baseVol, $img)
        $ErrorActionPreference = "Continue"
        $c = $item.Commit
        $vol = $item.Volume
        $dir = $item.ExportDir
        $log = New-Object System.Collections.Generic.List[string]
        $ok = $true

        try {
            $out = & docker volume create $vol 2>&1
            if ($LASTEXITCODE -ne 0) { throw "docker volume create $vol failed: $out" }

            $clean = "rm -rf /dst/.build /dst/*.hex /dst/tests/imper0502 && find /dst/keyboards /dst/layouts/default /dst/users -maxdepth 1 -type l -delete"
            $cpOut = & docker run --rm -v "${baseVol}:/src:ro" -v "${vol}:/dst" $img sh -c "cp -a /src/. /dst/ && $clean" 2>&1
            if ($LASTEXITCODE -ne 0) { throw "volume clone failed: $cpOut" }

            $cmds = @("git config --global --add safe.directory '*'", "make link")
            if ($item.HasTests)   { $cmds += 'make -j$(nproc) test' }
            if ($item.HasQmkJson) { $cmds += 'qmk userspace-compile -j $(nproc)' }
            if ($item.HasDraw)    { $cmds += "make draw", "git diff --exit-code -- draw/" }
            $shCmd = $cmds -join " && "

            $dockerArgs = @(
                "run", "--rm",
                "-v", "${dir}:/qmk_userspace",
                "-v", "${vol}:/qmk_firmware"
            )
            if ($item.HasTests) {
                $testDir = Join-Path $dir "tests\imper0502"
                $dockerArgs += @("-v", "${testDir}:/qmk_firmware/tests/imper0502")
            }
            $dockerArgs += @("-w", "/qmk_userspace", $img, "sh", "-c", $shCmd)

            $runOut = & docker @dockerArgs 2>&1
            $exitCode = $LASTEXITCODE
            foreach ($line in $runOut) { $log.Add($line.ToString()) }
            if ($exitCode -ne 0) { $ok = $false }
        } catch {
            $ok = $false
            $log.Add($_.Exception.Message)
        } finally {
            & docker volume rm $vol *> $null
        }

        return @{
            Commit = $c
            Success = $ok
            Lines = $log.ToArray()
        }
    }

    while ($queue.Count -gt 0 -or $jobs.Count -gt 0) {
        while ($queue.Count -gt 0 -and $jobs.Count -lt $MaxParallel) {
            $item = $queue.Dequeue()
            Write-Host ("Starting {0} ({1})..." -f $item.Commit, $item.Subject)
            $job = Start-Job -ScriptBlock $worker -ArgumentList $item, $BaseVolume, $Image
            $jobs[$item.Commit] = $job
        }

        $doneKeys = @()
        foreach ($k in $jobs.Keys) {
            $j = $jobs[$k]
            if ($j.State -in @("Completed", "Failed", "Stopped")) {
                $res = Receive-Job -Job $j
                Remove-Job -Job $j
                $results[$k] = $res
                $doneKeys += $k
            }
        }
        foreach ($k in $doneKeys) { $jobs.Remove($k) }
        if ($jobs.Count -gt 0) { Start-Sleep -Milliseconds 500 }
    }

    $stopwatch.Stop()
    Write-Host ""
    Write-Host "=== Commit Verification Summary ==="
    $anyFailed = $false
    foreach ($item in $plan) {
        $c = $item.Commit
        switch ($item.Mode) {
            "NoTarget" {
                Write-Host ("{0}  [SKIP]  no verifiable target  ({1})" -f $c, $item.Subject)
            }
            "Reuse" {
                $orig = $item.ReuseOf
                if (-not $results.ContainsKey($orig)) {
                    Write-Host ("{0}  [SKIP]  no verifiable target (same tree as {1})  ({2})" -f $c, $orig, $item.Subject)
                } else {
                    $origOk = $results[$orig].Success
                    if (-not $origOk) { $anyFailed = $true }
                    $tag = if ($origOk) { "PASS" } else { "FAIL" }
                    Write-Host ("{0}  [{1}]  reused {2} (same tree)  ({3})" -f $c, $tag, $orig, $item.Subject)
                }
            }
            "Run" {
                $res = $results[$c]
                $lines = @($res.Lines | ForEach-Object { ($_ -replace '\x1B\[[0-9;?]*[ -/]*[@-~]', '' -replace '\r', '') })
                $parts = New-Object System.Collections.Generic.List[string]
                $verifiedOk = $res.Success

                if ($item.HasTests) {
                    $passedLine = ($lines | Where-Object { $_ -match '\[\s+PASSED\s+\]\s+(\d+)\s+tests\.' } | Select-Object -Last 1)
                    if ($passedLine -and $passedLine -match '\[\s+PASSED\s+\]\s+(\d+)\s+tests\.') {
                        $parts.Add("test: $($Matches[1]) passed")
                    } else {
                        $parts.Add("test: failed/missing")
                        $verifiedOk = $false
                    }
                }
                if ($item.HasQmkJson) {
                    $builds = @($lines | Where-Object { $_ -match '^Build\s+\S+\s+\[.+\]$' } | ForEach-Object { ($_ -replace '^Build\s+', '' -replace '\s+', ' ').Trim() })
                    if ($builds.Count -gt 0) {
                        $parts.Add("build: " + ($builds -join ", "))
                    } else {
                        $parts.Add("build: failed/missing")
                        $verifiedOk = $false
                    }
                }
                if ($item.HasDraw) {
                    $drawn = @($lines | Where-Object { $_ -match '^draw\s+split_4x6_\d+' })
                    if ($drawn.Count -gt 0) {
                        $parts.Add("draw: $($drawn.Count) SVGs")
                    } else {
                        $parts.Add("draw: failed/missing")
                        $verifiedOk = $false
                    }
                }

                $res.Success = $verifiedOk
                $tag = if ($verifiedOk) { "PASS" } else { "FAIL" }
                if (-not $verifiedOk) { $anyFailed = $true }
                Write-Host ("{0}  [{1}]  {2}  ({3})" -f $c, $tag, ($parts -join " | "), $item.Subject)

                if (-not $verifiedOk) {
                    Write-Host "--- $c failure output (tail 40) ---"
                    $lines | Select-Object -Last 40 | ForEach-Object { Write-Host $_ }
                }
            }
        }
    }
    Write-Host ("Elapsed: {0:mm\:ss} ({1:N1}s)" -f $stopwatch.Elapsed, $stopwatch.Elapsed.TotalSeconds)

    if ($anyFailed) { exit 1 }
} finally {
    $ErrorActionPreference = "Continue"
    foreach ($v in $createdVolumes) {
        & docker volume rm $v *> $null
    }
    if ($tempRoot -and $tempRoot.StartsWith($systemTemp, [System.StringComparison]::OrdinalIgnoreCase) -and (Test-Path -LiteralPath $tempRoot)) {
        Remove-Item -LiteralPath $tempRoot -Recurse -Force
    }
}
