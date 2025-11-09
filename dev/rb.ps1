param(
    [Parameter(Position=0)]
    [string]$Command,
	[Parameter(Position=1)]
    [string]$Message
)

switch ($Command) {
	"push" {
		if (-not $Message) {
			Write-Host "❗ You must provide a commit message." -ForegroundColor Red
			Write-Host "Example: rb push 'fix login issue'" -ForegroundColor Yellow
			exit 1
		}

		# Get current branch name
		$branch = git rev-parse --abbrev-ref HEAD

		Write-Host ""
		Write-Host "✅ Committing and pushing to branch: $branch" -ForegroundColor Cyan
		Write-Host "------------------------------------------------" -ForegroundColor DarkGray

		git add .
		git commit -m "$Message"
		git push origin $branch

		if ($LASTEXITCODE -eq 0) {
			Write-Host "✅ Pushed successfully to '$branch'" -ForegroundColor Green
		} else {
			Write-Host "⚠️ Push failed" -ForegroundColor Red
		}
	}
    "reset" {
        # Try to read the compose name directly from docker-compose.yml
        $composeFile = Join-Path (Get-Location) "docker-compose.yml"
        $projectName = $null

        if (Test-Path $composeFile) {
            $line = Get-Content $composeFile | Select-String -Pattern '^name:' | Select-Object -First 1
            if ($line) {
                $projectName = ($line.ToString().Split(':')[1]).Trim()
            }
        }

        if (-not $projectName) {
            $projectName = Split-Path -Leaf (Get-Location)
        }

        Write-Host ""
        Write-Host "🔄 Resetting Docker environment: $projectName" -ForegroundColor Cyan
        Write-Host "--------------------------------------------" -ForegroundColor DarkGray

        docker compose down -v
        if ($LASTEXITCODE -ne 0) {
            Write-Host "⚠️  Failed during 'docker compose down -v'" -ForegroundColor Red
            exit 1
        }

        docker compose build
        if ($LASTEXITCODE -ne 0) {
            Write-Host "⚠️  Failed during 'docker compose build'" -ForegroundColor Red
            exit 1
        }

        docker compose up -d
        if ($LASTEXITCODE -eq 0) {
            Write-Host "✅ Environment '$projectName' is now running (detached)" -ForegroundColor Green
            Write-Host "   Use 'docker compose logs -f' to view logs." -ForegroundColor DarkGray
        }
    }
    Default {
		Write-Host "Usage: rb reset" -ForegroundColor Yellow
	}
}
