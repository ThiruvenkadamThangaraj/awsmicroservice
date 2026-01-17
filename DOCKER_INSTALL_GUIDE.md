# Docker Desktop Installation Guide for Windows

## Step 1: Download Docker Desktop

### Option A: Using Web Browser (Recommended)
1. Open your web browser
2. Go to: **https://www.docker.com/products/docker-desktop**
3. Click the **"Download for Windows"** button
4. The file "Docker Desktop Installer.exe" will download (~500MB)

### Option B: Using PowerShell (Direct Download)
```powershell
# Download Docker Desktop installer
$url = "https://desktop.docker.com/win/main/amd64/Docker%20Desktop%20Installer.exe"
$output = "$env:USERPROFILE\Downloads\DockerDesktopInstaller.exe"

Write-Host "Downloading Docker Desktop..." -ForegroundColor Yellow
Invoke-WebRequest -Uri $url -OutFile $output
Write-Host "Download complete!" -ForegroundColor Green
Write-Host "File saved to: $output" -ForegroundColor Cyan
```

## Step 2: System Requirements Check

Before installing, verify your system meets requirements:

```powershell
# Check Windows version
Write-Host "Windows Version:" -ForegroundColor Cyan
Get-ComputerInfo | Select-Object WindowsProductName, WindowsVersion

# Check if WSL 2 is available (required for Docker)
Write-Host "`nWSL Status:" -ForegroundColor Cyan
wsl --status
```

**Requirements:**
- Windows 10 64-bit: Pro, Enterprise, or Education (Build 19041 or higher)
- OR Windows 11 64-bit
- WSL 2 feature enabled
- Virtualization enabled in BIOS

## Step 3: Enable WSL 2 (Required for Docker)

If WSL is not installed, run these commands:

```powershell
# Run PowerShell as Administrator
# Right-click Windows Start → "Windows PowerShell (Admin)"

# Enable WSL feature
wsl --install

# This will:
# 1. Enable WSL
# 2. Install Ubuntu (default Linux distribution)
# 3. Require a restart

# After restart, set WSL 2 as default
wsl --set-default-version 2
```

**Important**: You MUST restart your computer after installing WSL!

## Step 4: Install Docker Desktop

### Installation Steps:
1. **Locate the installer**
   - Go to your Downloads folder
   - Find "Docker Desktop Installer.exe"

2. **Run the installer**
   - Double-click "Docker Desktop Installer.exe"
   - Click "Yes" if Windows asks for permission

3. **Configuration during installation**
   - ✅ Check "Use WSL 2 instead of Hyper-V" (recommended)
   - ✅ Check "Add shortcut to desktop" (optional)
   - Click "Ok"

4. **Wait for installation** (takes 2-5 minutes)

5. **Installation complete**
   - Click "Close and restart" when prompted
   - Your computer will restart

### PowerShell Installation (Alternative):
```powershell
# Run PowerShell as Administrator
Start-Process -FilePath "$env:USERPROFILE\Downloads\DockerDesktopInstaller.exe" -Wait
```

## Step 5: Start Docker Desktop

### After Computer Restart:

1. **Launch Docker Desktop**
   - Press Windows key
   - Type "Docker Desktop"
   - Click to open

2. **First Launch Setup**
   - Accept the Docker Subscription Service Agreement
   - Click "Accept"

3. **Wait for Docker to start** (1-2 minutes)
   - You'll see "Docker Desktop is starting..."
   - Wait until it shows "Docker Desktop is running"

4. **Verify it's running**
   - Look for Docker icon in system tray (bottom-right)
   - Icon should be solid (not animated)
   - Hover over it - should say "Docker Desktop is running"

## Step 6: Verify Installation

Open PowerShell and run:

```powershell
# Check Docker version
docker --version

# Check Docker Compose version
docker-compose --version

# Test Docker is working
docker run hello-world
```

**Expected output:**
```
Hello from Docker!
This message shows that your installation appears to be working correctly.
```

## Step 7: Configure Docker Desktop (Recommended Settings)

1. **Open Docker Desktop**
2. **Click the gear icon (⚙️)** → Settings
3. **Configure these settings:**

### General Settings:
- ✅ Start Docker Desktop when you log in
- ✅ Use WSL 2 based engine

### Resources:
- **Memory**: Allocate at least 4GB (8GB recommended)
- **CPUs**: Allocate at least 2 CPUs (4 recommended)
- **Disk**: At least 20GB

### Docker Engine (keep default)

4. **Click "Apply & Restart"**

## Step 8: Test with Your Project

Once Docker is running:

```powershell
# Navigate to project
cd C:\Users\thiru_qoss8b1\Documents\Thiru\awsmicroservice

# Start your application
docker-compose up

# You should see:
# - Containers starting
# - LocalStack starting
# - Application starting
# - No errors!
```

## Troubleshooting

### Problem: "WSL 2 installation is incomplete"
**Solution:**
```powershell
# Download WSL 2 kernel update
Start-Process "https://aka.ms/wsl2kernel"
# Install it, then restart Docker Desktop
```

### Problem: "Docker Desktop failed to start"
**Solution:**
1. Restart your computer
2. Enable virtualization in BIOS:
   - Restart computer
   - Press F2/F10/DEL during boot (depends on manufacturer)
   - Find "Virtualization Technology" or "Intel VT-x" or "AMD-V"
   - Enable it
   - Save and exit

### Problem: "Hardware assisted virtualization and data execution protection must be enabled"
**Solution:**
```powershell
# Check if virtualization is enabled
Get-ComputerInfo | Select-Object HyperVisorPresent, HyperVRequirementVirtualizationFirmwareEnabled
```
If False, enable in BIOS as above.

### Problem: Docker is slow
**Solution:**
1. Open Docker Desktop → Settings → Resources
2. Increase Memory to 8GB
3. Increase CPUs to 4
4. Click "Apply & Restart"

## Quick Reference Commands

```powershell
# Start Docker Desktop (if not auto-starting)
Start-Process "C:\Program Files\Docker\Docker\Docker Desktop.exe"

# Check if Docker is running
docker ps

# Stop all containers
docker stop $(docker ps -aq)

# Remove all containers
docker rm $(docker ps -aq)

# View Docker Desktop logs
# Docker Desktop → Troubleshoot → View logs

# Restart Docker Desktop
# Click Docker icon in tray → Restart
```

## Complete Setup Checklist

- [ ] Windows 10/11 Pro/Enterprise/Education installed
- [ ] WSL 2 installed and enabled
- [ ] Docker Desktop downloaded
- [ ] Docker Desktop installed
- [ ] Computer restarted after installation
- [ ] Docker Desktop launched and running (green icon)
- [ ] `docker --version` shows version number
- [ ] `docker run hello-world` succeeds
- [ ] Settings configured (4GB memory, 2 CPUs minimum)

## What's Next?

Once Docker is running, test your microservice project:

```powershell
cd C:\Users\thiru_qoss8b1\Documents\Thiru\awsmicroservice
docker-compose up
```

Wait 2-3 minutes, then visit:
- **Application**: http://localhost:8080/actuator/health
- **LocalStack**: http://localhost:4566

## Cost

✅ **Docker Desktop is FREE for:**
- Personal use
- Small businesses (< 250 employees AND < $10M revenue)
- Education
- Open source projects

## Support Resources

- **Docker Documentation**: https://docs.docker.com/desktop/install/windows-install/
- **WSL 2 Setup**: https://docs.microsoft.com/en-us/windows/wsl/install
- **Docker Desktop Issues**: https://github.com/docker/for-win/issues

---

**Ready?** Start with Step 1 - Download Docker Desktop!

After installation and Docker is running, come back and run:
```powershell
docker-compose up
```

Good luck! 🚀
