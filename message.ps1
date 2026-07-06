#requires -Version 5.1
<#
    SETTING SOFT - System Tuning Console (Monochrome / Black-Ops Terminal Theme)
    --------------------------------------------------
    Run as Administrator for full functionality.
    Right-click -> Run with PowerShell
    or:  powershell -ExecutionPolicy Bypass -File .\SettingSoft.ps1
    (Script auto-elevates via UAC if not already running as Admin.)
#>

# =========================================================
# SELF-ELEVATE TO ADMINISTRATOR
# =========================================================
$IsAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $IsAdmin) {
    try {
        $scriptPath = $PSCommandPath
        if (-not $scriptPath) { $scriptPath = $MyInvocation.MyCommand.Path }
        Start-Process -FilePath "powershell.exe" -ArgumentList @("-NoProfile","-ExecutionPolicy","Bypass","-File","`"$scriptPath`"") -Verb RunAs
        exit
    } catch {
        Write-Warning "Could not elevate to Administrator. Some tweaks will be skipped."
    }
}

Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase

$IsAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

$Global:Orig = @{}

[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="SETTING SOFT" Height="700" Width="1080"
        WindowStartupLocation="CenterScreen"
        Background="#000000" FontFamily="Consolas"
        WindowStyle="None" AllowsTransparency="True" ResizeMode="CanMinimize">
  <Border BorderBrush="#FFFFFF" BorderThickness="1.6" CornerRadius="10" Background="#000000">
    <Border.Effect>
      <DropShadowEffect Color="#FFFFFF" BlurRadius="24" ShadowDepth="0" Opacity="0.28"/>
    </Border.Effect>
    <Grid>
      <Grid.RowDefinitions>
        <RowDefinition Height="52"/>
        <RowDefinition Height="*"/>
      </Grid.RowDefinitions>

      <!-- ================= TOP BAR ================= -->
      <Grid Grid.Row="0" Margin="18,0,12,0" x:Name="TopBar">
        <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
          <TextBlock Text="⚙" FontSize="17" Foreground="#FFFFFF" Margin="0,0,8,0" FontFamily="Segoe UI"/>
          <TextBlock Text="SETTING" FontSize="16" FontWeight="Bold" Foreground="White" VerticalAlignment="Center" FontFamily="Segoe UI"/>
          <TextBlock Text=" SOFT" FontSize="16" FontWeight="Bold" Foreground="#B5B5B5" VerticalAlignment="Center" FontFamily="Segoe UI"/>
        </StackPanel>
        <StackPanel Orientation="Horizontal" HorizontalAlignment="Right" VerticalAlignment="Center">
          <Border Background="#121212" CornerRadius="4" Padding="10,4" Margin="0,0,14,0" BorderBrush="#3A3A3A" BorderThickness="1">
            <StackPanel Orientation="Horizontal">
              <TextBlock x:Name="StatusDot" Text="●" Foreground="#3ddc84" FontSize="10" VerticalAlignment="Center" Margin="0,0,6,0" FontFamily="Segoe UI"/>
              <TextBlock x:Name="StatusText" Text="READY" Foreground="#dadada" FontSize="11" FontWeight="Bold" VerticalAlignment="Center" FontFamily="Segoe UI"/>
            </StackPanel>
          </Border>
          <Button x:Name="BtnMin" Content="—" Width="28" Height="28" Background="Transparent" Foreground="#8a8a8a" BorderThickness="0" Margin="0,0,2,0" Cursor="Hand" FontFamily="Segoe UI"/>
          <Button x:Name="BtnClose" Content="✕" Width="28" Height="28" Background="Transparent" Foreground="#8a8a8a" BorderThickness="0" Cursor="Hand" FontFamily="Segoe UI"/>
        </StackPanel>
      </Grid>

      <!-- ================= BODY ================= -->
      <Grid Grid.Row="1" Margin="14,0,14,14">
        <Grid.ColumnDefinitions>
          <ColumnDefinition Width="235"/>
          <ColumnDefinition Width="10"/>
          <ColumnDefinition Width="*"/>
        </Grid.ColumnDefinitions>

        <!-- ============ LEFT: STAGES ============ -->
        <Border Grid.Column="0" Background="#0D0D0D" CornerRadius="8" BorderBrush="#2E2E2E" BorderThickness="1" Padding="14">
          <DockPanel>
            <TextBlock DockPanel.Dock="Top" Text="◆ STAGES" Foreground="#FFFFFF" FontSize="11" FontWeight="Bold" Margin="0,0,0,10" FontFamily="Segoe UI"/>

            <StackPanel DockPanel.Dock="Bottom">
              <Border Height="1" Background="#2E2E2E" Margin="0,10,0,10"/>
              <TextBlock Text="◆ PROGRESS" Foreground="#8a8a8a" FontSize="10" FontWeight="Bold" Margin="0,0,0,6" FontFamily="Segoe UI"/>
              <Grid Margin="0,0,0,4">
                <Border Background="#161616" CornerRadius="6" Height="10">
                  <Border x:Name="ProgressFill" CornerRadius="6" HorizontalAlignment="Left" Width="0">
                    <Border.Background>
                      <LinearGradientBrush StartPoint="0,0" EndPoint="1,0">
                        <GradientStop Color="#FFFFFF" Offset="0"/>
                        <GradientStop Color="#9A9A9A" Offset="1"/>
                      </LinearGradientBrush>
                    </Border.Background>
                  </Border>
                </Border>
              </Grid>
              <TextBlock x:Name="ProgressPercent" Text="0%" Foreground="#8a8a90" FontSize="10" Margin="0,4,0,14" FontFamily="Segoe UI"/>

              <Button x:Name="BtnRun" Content="▶  RUN SETTING SOFT" Height="46" FontSize="12.5" FontWeight="Bold" Foreground="Black" Cursor="Hand" BorderThickness="0" Margin="0,0,0,8" FontFamily="Segoe UI">
                <Button.Template>
                  <ControlTemplate TargetType="Button">
                    <Border x:Name="RunBorder" CornerRadius="7" Background="{TemplateBinding Background}">
                      <Border.Effect>
                        <DropShadowEffect Color="#FFFFFF" BlurRadius="16" ShadowDepth="0" Opacity="0.45"/>
                      </Border.Effect>
                      <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                    </Border>
                    <ControlTemplate.Triggers>
                      <Trigger Property="IsMouseOver" Value="True">
                        <Setter TargetName="RunBorder" Property="Opacity" Value="0.82"/>
                      </Trigger>
                    </ControlTemplate.Triggers>
                  </ControlTemplate>
                </Button.Template>
                <Button.Background>
                  <LinearGradientBrush StartPoint="0,0" EndPoint="1,0">
                    <GradientStop Color="#FFFFFF" Offset="0"/>
                    <GradientStop Color="#D2D2D2" Offset="0.55"/>
                    <GradientStop Color="#8A8A8A" Offset="1"/>
                  </LinearGradientBrush>
                </Button.Background>
              </Button>

              <Button x:Name="BtnRestore" Content="↺  RESTORE ORIGINAL" Height="38" FontSize="11.5" FontWeight="Bold" Foreground="#FFFFFF" Background="#121212" BorderBrush="#4A4A4A" BorderThickness="1.2" Cursor="Hand" Margin="0,0,0,8" FontFamily="Segoe UI">
                <Button.Template>
                  <ControlTemplate TargetType="Button">
                    <Border x:Name="RestoreBorder" CornerRadius="7" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}">
                      <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                    </Border>
                    <ControlTemplate.Triggers>
                      <Trigger Property="IsMouseOver" Value="True">
                        <Setter TargetName="RestoreBorder" Property="BorderBrush" Value="#FFFFFF"/>
                      </Trigger>
                    </ControlTemplate.Triggers>
                  </ControlTemplate>
                </Button.Template>
              </Button>

              <Button x:Name="BtnDiscord" Content="💬  JOIN DISCORD" Height="36" FontSize="11.5" FontWeight="Bold" Foreground="#FFFFFF" Background="#0B0B14" BorderBrush="#5865F2" BorderThickness="1.2" Cursor="Hand" Margin="0,0,0,8" FontFamily="Segoe UI">
                <Button.Template>
                  <ControlTemplate TargetType="Button">
                    <Border x:Name="DiscordBorder" CornerRadius="7" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}">
                      <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                    </Border>
                    <ControlTemplate.Triggers>
                      <Trigger Property="IsMouseOver" Value="True">
                        <Setter TargetName="DiscordBorder" Property="Background" Value="#5865F2"/>
                      </Trigger>
                    </ControlTemplate.Triggers>
                  </ControlTemplate>
                </Button.Template>
              </Button>

              <Grid>
                <Grid.ColumnDefinitions>
                  <ColumnDefinition Width="*"/>
                  <ColumnDefinition Width="8"/>
                  <ColumnDefinition Width="*"/>
                </Grid.ColumnDefinitions>
                <Button x:Name="BtnClear" Grid.Column="0" Content="CLEAR" Height="38" FontSize="11" FontWeight="Bold" Foreground="#9a9aa0" Background="#121212" BorderBrush="#2E2E2E" BorderThickness="1" Cursor="Hand" FontFamily="Segoe UI">
                  <Button.Template>
                    <ControlTemplate TargetType="Button">
                      <Border CornerRadius="7" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}">
                        <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                      </Border>
                    </ControlTemplate>
                  </Button.Template>
                </Button>
                <Button x:Name="BtnExit" Grid.Column="2" Content="EXIT" Height="38" FontSize="11" FontWeight="Bold" Foreground="#D9D9D9" Background="#121212" BorderBrush="#4A4A4A" BorderThickness="1" Cursor="Hand" FontFamily="Segoe UI">
                  <Button.Template>
                    <ControlTemplate TargetType="Button">
                      <Border CornerRadius="7" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}">
                        <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                      </Border>
                    </ControlTemplate>
                  </Button.Template>
                </Button>
              </Grid>
            </StackPanel>

            <ScrollViewer VerticalScrollBarVisibility="Auto">
              <StackPanel x:Name="StagesPanel"/>
            </ScrollViewer>
          </DockPanel>
        </Border>

        <!-- ============ RIGHT SIDE ============ -->
        <Grid Grid.Column="2">
          <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="10"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="10"/>
            <RowDefinition Height="90"/>
          </Grid.RowDefinitions>

          <!-- SYSTEM INFO -->
          <Border Grid.Row="0" Background="#0D0D0D" CornerRadius="8" BorderBrush="#2E2E2E" BorderThickness="1" Padding="14,12">
            <StackPanel>
              <TextBlock Text="◆ SYSTEM INFO" Foreground="#FFFFFF" FontSize="11" FontWeight="Bold" Margin="0,0,0,10" FontFamily="Segoe UI"/>
              <UniformGrid Rows="1" Columns="4">
                <StackPanel Margin="0,0,10,0">
                  <TextBlock Text="OS" Foreground="#8a8a8a" FontSize="9" FontFamily="Segoe UI"/>
                  <TextBlock x:Name="TxtOS" Text="-" Foreground="#EDEDED" FontSize="11.5" Margin="0,3,0,0" TextWrapping="Wrap"/>
                </StackPanel>
                <StackPanel Margin="0,0,10,0">
                  <TextBlock Text="CPU" Foreground="#8a8a8a" FontSize="9" FontFamily="Segoe UI"/>
                  <TextBlock x:Name="TxtCPU" Text="-" Foreground="#EDEDED" FontSize="11.5" Margin="0,3,0,0" TextWrapping="Wrap"/>
                </StackPanel>
                <StackPanel Margin="0,0,10,0">
                  <TextBlock Text="RAM" Foreground="#8a8a8a" FontSize="9" FontFamily="Segoe UI"/>
                  <TextBlock x:Name="TxtRAM" Text="-" Foreground="#EDEDED" FontSize="11.5" Margin="0,3,0,0"/>
                </StackPanel>
                <StackPanel>
                  <TextBlock Text="NET" Foreground="#8a8a8a" FontSize="9" FontFamily="Segoe UI"/>
                  <TextBlock x:Name="TxtNET" Text="-" Foreground="#EDEDED" FontSize="11.5" Margin="0,3,0,0"/>
                </StackPanel>
              </UniformGrid>
            </StackPanel>
          </Border>

          <!-- OUTPUT LOG -->
          <Border Grid.Row="2" Background="#0D0D0D" CornerRadius="8" BorderBrush="#2E2E2E" BorderThickness="1" Padding="14,12">
            <DockPanel>
              <TextBlock DockPanel.Dock="Top" Text="◆ OUTPUT LOG" Foreground="#FFFFFF" FontSize="11" FontWeight="Bold" Margin="0,0,0,8" FontFamily="Segoe UI"/>
              <ListBox x:Name="ListLog" Background="Transparent" BorderThickness="0" Foreground="#c8c8ce" FontFamily="Consolas" FontSize="12.3">
                <ListBox.ItemContainerStyle>
                  <Style TargetType="ListBoxItem">
                    <Setter Property="Padding" Value="0,1"/>
                    <Setter Property="Background" Value="Transparent"/>
                    <Setter Property="Focusable" Value="False"/>
                  </Style>
                </ListBox.ItemContainerStyle>
              </ListBox>
            </DockPanel>
          </Border>

          <!-- CURRENT TASK -->
          <Border Grid.Row="4" Background="#0D0D0D" CornerRadius="8" BorderBrush="#2E2E2E" BorderThickness="1" Padding="14,10">
            <StackPanel>
              <TextBlock Text="◆ CURRENT TASK" Foreground="#FFFFFF" FontSize="11" FontWeight="Bold" Margin="0,0,0,8" FontFamily="Segoe UI"/>
              <TextBlock x:Name="TxtCurrentTask" Text="Waiting to start..." Foreground="#8a8a90" FontSize="12.5" TextWrapping="Wrap"/>
            </StackPanel>
          </Border>
        </Grid>
      </Grid>
    </Grid>
  </Border>
</Window>
"@

$reader = New-Object System.Xml.XmlNodeReader $xaml
$window = [Windows.Markup.XamlReader]::Load($reader)

# ---------- Controls ----------
$TopBar          = $window.FindName("TopBar")
$BtnMin          = $window.FindName("BtnMin")
$BtnClose        = $window.FindName("BtnClose")
$StatusDot       = $window.FindName("StatusDot")
$StatusText      = $window.FindName("StatusText")

$StagesPanel     = $window.FindName("StagesPanel")
$ProgressFill    = $window.FindName("ProgressFill")
$ProgressPercent = $window.FindName("ProgressPercent")
$BtnRun          = $window.FindName("BtnRun")
$BtnRestore      = $window.FindName("BtnRestore")
$BtnDiscord      = $window.FindName("BtnDiscord")
$BtnClear        = $window.FindName("BtnClear")
$BtnExit         = $window.FindName("BtnExit")

$TxtOS  = $window.FindName("TxtOS")
$TxtCPU = $window.FindName("TxtCPU")
$TxtRAM = $window.FindName("TxtRAM")
$TxtNET = $window.FindName("TxtNET")

$ListLog         = $window.FindName("ListLog")
$TxtCurrentTask  = $window.FindName("TxtCurrentTask")

$TopBar.Add_MouseLeftButtonDown({ $window.DragMove() })
$BtnMin.Add_Click({ $window.WindowState = 'Minimized' })
$BtnClose.Add_Click({ $window.Close() })
$BtnExit.Add_Click({ $window.Close() })
$BtnDiscord.Add_Click({
    try { Start-Process "https://discord.gg/Xs4wrXVXj" } catch { Add-Log "Could not open Discord link" "warn" }
})

# =========================================================
# STAGE DEFINITIONS
# =========================================================
$Global:StageDefs = @(
    @{ Name = "POWER & PRIORITY"; Icon = "⚡" }
    @{ Name = "GAME MODE";        Icon = "🎮" }
    @{ Name = "NETWORK TUNING";   Icon = "◈" }
    @{ Name = "ADVANCED TWEAKS";  Icon = "⚔" }
    @{ Name = "SERVICES";         Icon = "☰" }
    @{ Name = "SYSTEM CLEANUP";   Icon = "🧹" }
    @{ Name = "WINDOWS UX";       Icon = "▣" }
    @{ Name = "SYSTEM REPAIR";    Icon = "✓" }
)

# Color palette for stage state visuals
$Global:Palette = @{
    PendingBg     = "#121212"
    PendingBorder = "#2E2E2E"
    PendingText   = "#767676"
    ActiveBg      = "#FFFFFF"
    ActiveBorder  = "#FFFFFF"
    ActiveText    = "#000000"
    DoneBg        = "#0E1A12"
    DoneBorder    = "#3ddc84"
    DoneText      = "#3ddc84"
}

$Global:StageBorders = @{}
$Global:StageTexts = @{}
$Global:StageStatus = @{}
foreach ($s in $Global:StageDefs) {
    $b = New-Object System.Windows.Controls.Border
    $b.CornerRadius = 6
    $b.Padding = "10,9"
    $b.Margin = "0,0,0,6"
    $b.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString($Global:Palette.PendingBg)
    $b.BorderThickness = 1
    $b.BorderBrush = [System.Windows.Media.BrushConverter]::new().ConvertFromString($Global:Palette.PendingBorder)

    $sp = New-Object System.Windows.Controls.StackPanel
    $sp.Orientation = "Horizontal"

    $icon = New-Object System.Windows.Controls.TextBlock
    $icon.Text = $s.Icon
    $icon.FontSize = 12
    $icon.Margin = "0,0,8,0"
    $icon.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString($Global:Palette.PendingText)
    $icon.FontFamily = "Segoe UI"

    $txt = New-Object System.Windows.Controls.TextBlock
    $txt.Text = $s.Name
    $txt.FontSize = 11
    $txt.FontWeight = "Bold"
    $txt.VerticalAlignment = "Center"
    $txt.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString($Global:Palette.PendingText)
    $txt.FontFamily = "Segoe UI"

    [void]$sp.Children.Add($icon)
    [void]$sp.Children.Add($txt)
    $b.Child = $sp
    [void]$StagesPanel.Children.Add($b)

    $Global:StageBorders[$s.Name] = $b
    $Global:StageTexts[$s.Name] = $txt
    $Global:StageStatus[$s.Name] = 'pending'
}

function Set-StageVisual($name, $status) {
    if (-not $Global:StageBorders.ContainsKey($name)) { return }
    $b = $Global:StageBorders[$name]
    $t = $Global:StageTexts[$name]
    $Global:StageStatus[$name] = $status
    switch ($status) {
        'active' {
            $b.Background   = [System.Windows.Media.BrushConverter]::new().ConvertFromString($Global:Palette.ActiveBg)
            $b.BorderBrush  = [System.Windows.Media.BrushConverter]::new().ConvertFromString($Global:Palette.ActiveBorder)
            $t.Foreground   = [System.Windows.Media.BrushConverter]::new().ConvertFromString($Global:Palette.ActiveText)
        }
        'done' {
            $b.Background   = [System.Windows.Media.BrushConverter]::new().ConvertFromString($Global:Palette.DoneBg)
            $b.BorderBrush  = [System.Windows.Media.BrushConverter]::new().ConvertFromString($Global:Palette.DoneBorder)
            $t.Foreground   = [System.Windows.Media.BrushConverter]::new().ConvertFromString($Global:Palette.DoneText)
        }
        default {
            $b.Background   = [System.Windows.Media.BrushConverter]::new().ConvertFromString($Global:Palette.PendingBg)
            $b.BorderBrush  = [System.Windows.Media.BrushConverter]::new().ConvertFromString($Global:Palette.PendingBorder)
            $t.Foreground   = [System.Windows.Media.BrushConverter]::new().ConvertFromString($Global:Palette.PendingText)
        }
    }
}

function Reset-AllStagesVisual {
    foreach ($key in $Global:StageBorders.Keys) { Set-StageVisual $key 'pending' }
}

# =========================================================
# LOGGING / STATUS HELPERS
# =========================================================
function Refresh-UI {
    $frame = New-Object System.Windows.Threading.DispatcherFrame
    $callback = [System.Windows.Threading.DispatcherOperationCallback]{
        param($f); $f.Continue = $false; return $null
    }
    [void]$window.Dispatcher.BeginInvoke([System.Windows.Threading.DispatcherPriority]::Background, $callback, $frame)
    [System.Windows.Threading.Dispatcher]::PushFrame($frame)
}

function Add-Log($text, $kind = "info") {
    $ts = Get-Date -Format "HH:mm:ss"
    $color = switch ($kind) {
        "success" { "#3ddc84" }
        "warn"    { "#E6A339" }
        "title"   { "#FFFFFF" }
        default   { "#c8c8ce" }
    }
    $tb = New-Object System.Windows.Controls.TextBlock
    $tb.TextWrapping = "Wrap"
    $run1 = New-Object System.Windows.Documents.Run("[$ts] ")
    $run1.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#55555c")
    $run2 = New-Object System.Windows.Documents.Run($text)
    $run2.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString($color)
    if ($kind -eq "title") { $run2.FontWeight = "Bold" }
    [void]$tb.Inlines.Add($run1)
    [void]$tb.Inlines.Add($run2)
    [void]$ListLog.Items.Add($tb)
    $ListLog.ScrollIntoView($tb)
}

$Global:PulseAnim = New-Object System.Windows.Media.Animation.DoubleAnimation
$Global:PulseAnim.From = 1.0
$Global:PulseAnim.To = 0.25
$Global:PulseAnim.Duration = New-Object System.Windows.Duration ([TimeSpan]::FromSeconds(0.6))
$Global:PulseAnim.AutoReverse = $true
$Global:PulseAnim.RepeatBehavior = [System.Windows.Media.Animation.RepeatBehavior]::Forever

function Set-Status($text, $color) {
    $StatusText.Text = $text
    $StatusDot.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString($color)
    if ($text -eq "RUNNING") {
        $StatusDot.BeginAnimation([System.Windows.Controls.TextBlock]::OpacityProperty, $Global:PulseAnim)
    } else {
        $StatusDot.BeginAnimation([System.Windows.Controls.TextBlock]::OpacityProperty, $null)
        $StatusDot.Opacity = 1
    }
}

function Set-Progress($current, $total) {
    if ($total -le 0) { $total = 1 }
    $pct = [math]::Round(($current / $total) * 100)
    if ($pct -gt 100) { $pct = 100 }
    if ($pct -lt 0)   { $pct = 0 }
    $ProgressPercent.Text = "$pct%"
    $ProgressFill.Width = 195 * ($pct / 100)
}

function Play-CompletionChime {
    try {
        [System.Media.SystemSounds]::Asterisk.Play()
    } catch {}
    try {
        [console]::Beep(1046,110)
        [console]::Beep(1318,110)
        [console]::Beep(1568,160)
    } catch {}
}

# ---------- Load static spec ----------
function Get-ActiveAdapter {
    return Get-NetAdapter -Physical -ErrorAction SilentlyContinue |
        Where-Object { $_.Status -eq 'Up' } |
        Sort-Object -Property ifIndex |
        Select-Object -First 1
}

function Load-Spec {
    try {
        $os = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop
        $TxtOS.Text = ($os.Caption -replace "Microsoft ", "")
    } catch { $TxtOS.Text = "N/A" }

    try {
        $cpu = Get-CimInstance Win32_Processor -ErrorAction Stop | Select-Object -First 1
        $TxtCPU.Text = ($cpu.Name.Trim() -replace "\(R\)","" -replace "\(TM\)","")
    } catch { $TxtCPU.Text = "N/A" }

    try {
        $os2 = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop
        $ramGB = [math]::Round(($os2.TotalVisibleMemorySize / 1MB), 1)
        $TxtRAM.Text = "$ramGB GB"
    } catch { $TxtRAM.Text = "N/A" }

    try {
        $adapter = Get-ActiveAdapter
        if ($adapter -and $adapter.LinkSpeed) {
            $TxtNET.Text = "$([math]::Round($adapter.LinkSpeed / 1000000000,1)) Gbps"
        } else { $TxtNET.Text = "N/A" }
    } catch { $TxtNET.Text = "N/A" }
}
Load-Spec

# ---------- Real-time timer (ping when idle) ----------
$Global:IsRunning = $false
$timer = New-Object System.Windows.Threading.DispatcherTimer
$timer.Interval = [TimeSpan]::FromSeconds(2)
$timer.Add_Tick({
    try {
        if (-not $Global:IsRunning) {
            $p = Test-Connection -ComputerName 8.8.8.8 -Count 1 -ErrorAction SilentlyContinue
            if ($p) { $TxtNET.Text = "$([math]::Round($p.ResponseTime,0)) ms" } else { $TxtNET.Text = "N/A" }
        }
    } catch {}
})
$timer.Start()

Add-Log "SETTING SOFT initialized" "title"
Add-Log "OS: $($TxtOS.Text)"
Add-Log "CPU: $($TxtCPU.Text)"
Add-Log "RAM: $($TxtRAM.Text)"
if (-not $IsAdmin) { Add-Log "Not running as Administrator — some tweaks will be skipped" "warn" }
Add-Log "Hit [ RUN SETTING SOFT ] to unleash the tuning sequence"
Add-Log "Hit [ RESTORE ORIGINAL ] to roll everything back"

# =========================================================
# Optional services that can be safely disabled
# =========================================================
$Global:OptionalServices = @(
    "Fax","RemoteRegistry","WbioSrvc","bthserv",
    "XblAuthManager","XblGameSave","XboxNetApiSvc","XboxGipSvc",
    "Spooler","MapsBroker","RetailDemo","lfsvc","TabletInputService",
    "wisvc","SCardSvr","ScDeviceEnum","WerSvc"
)

function Disable-OptionalServices {
    $Global:Orig.ServiceStates = @{}
    $count = 0
    foreach ($svcName in $Global:OptionalServices) {
        try {
            $svc = Get-Service -Name $svcName -ErrorAction SilentlyContinue
            if ($svc) {
                $Global:Orig.ServiceStates[$svcName] = $svc.StartType
                Stop-Service -Name $svcName -Force -ErrorAction SilentlyContinue
                Set-Service -Name $svcName -StartupType Disabled -ErrorAction SilentlyContinue
                $count++
            }
        } catch {}
    }
    Add-Log "Disabled $count unnecessary services" "success"
}

function Restore-OptionalServices {
    if (-not $Global:Orig.ServiceStates -or $Global:Orig.ServiceStates.Count -eq 0) {
        Add-Log "No original service data found (SETTING SOFT may not have run yet this session)" "warn"
        return
    }
    foreach ($svcName in $Global:Orig.ServiceStates.Keys) {
        try {
            Set-Service -Name $svcName -StartupType $Global:Orig.ServiceStates[$svcName] -ErrorAction SilentlyContinue
            if ($Global:Orig.ServiceStates[$svcName] -eq 'Automatic') { Start-Service -Name $svcName -ErrorAction SilentlyContinue }
        } catch {}
    }
    Add-Log "All services restored" "success"
}

function Clear-AllCaches {
    $confirm = [System.Windows.MessageBox]::Show(
        "Clearing cache will also permanently empty the Recycle Bin.`nProceed?",
        "Confirm Cache Wipe",
        [System.Windows.MessageBoxButton]::YesNo,
        [System.Windows.MessageBoxImage]::Warning
    )

    $paths = @(
        "$env:TEMP\*","$env:WINDIR\Temp\*","$env:WINDIR\Prefetch\*",
        "$env:LOCALAPPDATA\D3DSCache\*","$env:LOCALAPPDATA\NVIDIA\DXCache\*","$env:LOCALAPPDATA\NVIDIA\GLCache\*",
        "$env:LOCALAPPDATA\AMD\DxCache\*","$env:LOCALAPPDATA\AMD\DxcCache\*",
        "$env:WINDIR\SoftwareDistribution\Download\*",
        "$env:LOCALAPPDATA\Microsoft\Windows\Explorer\thumbcache_*.db",
        "$env:LOCALAPPDATA\Google\Chrome\User Data\Default\Cache\*",
        "$env:LOCALAPPDATA\Microsoft\Edge\User Data\Default\Cache\*",
        "$env:LOCALAPPDATA\Mozilla\Firefox\Profiles\*\cache2\*",
        "$env:LOCALAPPDATA\FiveM\FiveM.app\cache\*","$env:LOCALAPPDATA\FiveM\FiveM.app\data\cache\*",
        "$env:USERPROFILE\Documents\Rockstar Games\GTA V\cache*"
    )
    foreach ($path in $paths) { try { Remove-Item -Path $path -Recurse -Force -ErrorAction SilentlyContinue } catch {} }

    if ($confirm -eq [System.Windows.MessageBoxResult]::Yes) {
        try {
            Get-ChildItem "$env:SystemDrive\`$Recycle.Bin" -Force -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
            Add-Log "Cache + Recycle Bin wiped clean" "success"
        } catch { Add-Log "Cache wiped (Recycle Bin partially failed)" "warn" }
    } else {
        Add-Log "Cache wiped (Recycle Bin skipped as chosen)" "success"
    }
}

function Set-NetworkAdapterTweaks {
    try {
        $adapter = Get-ActiveAdapter
        if (-not $adapter) { Add-Log "No active network adapter found" "warn"; return }
        $advProps = @{
            "Energy Efficient Ethernet" = "Disabled"; "Green Ethernet" = "Disabled"
            "Interrupt Moderation" = "Disabled"; "Flow Control" = "Disabled"
            "Large Send Offload V2 (IPv4)" = "Disabled"; "Large Send Offload V2 (IPv6)" = "Disabled"
            "Jumbo Packet" = "Disabled"; "Receive Side Scaling" = "Enabled"
        }
        $Global:Orig.NetAdapterName = $adapter.Name
        $Global:Orig.NetAdvProps = @{}
        foreach ($key in $advProps.Keys) {
            try {
                $prop = Get-NetAdapterAdvancedProperty -Name $adapter.Name -DisplayName $key -ErrorAction SilentlyContinue
                if ($prop) {
                    $Global:Orig.NetAdvProps[$key] = $prop.DisplayValue
                    Set-NetAdapterAdvancedProperty -Name $adapter.Name -DisplayName $key -DisplayValue $advProps[$key] -ErrorAction SilentlyContinue
                }
            } catch {}
        }
        Add-Log "Tuned Advanced Properties on $($adapter.Name)" "success"
    } catch { Add-Log "Some adapter properties aren't supported on this NIC" "warn" }
}

function Restore-NetworkAdapterTweaks {
    try {
        if (-not $Global:Orig.NetAdvProps -or -not $Global:Orig.NetAdapterName) {
            Add-Log "No original adapter data found" "warn"
            return
        }
        $adapterName = $Global:Orig.NetAdapterName
        if (-not (Get-NetAdapter -Name $adapterName -ErrorAction SilentlyContinue)) {
            Add-Log "Adapter '$adapterName' no longer found (removed/renamed?)" "warn"
            return
        }
        foreach ($key in $Global:Orig.NetAdvProps.Keys) {
            try { Set-NetAdapterAdvancedProperty -Name $adapterName -DisplayName $key -DisplayValue $Global:Orig.NetAdvProps[$key] -ErrorAction SilentlyContinue } catch {}
        }
        Add-Log "Adapter properties restored" "success"
    } catch {}
}

function Set-WindowsUxTweaks {
    $tweaks = @(
        @{ Path = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"; Name = "TaskbarAnimations"; Value = 0 }
        @{ Path = "HKCU:\Control Panel\Desktop"; Name = "UserPreferencesMask"; Value = ([byte[]](0x90,0x12,0x03,0x80,0x10,0x00,0x00,0x00)); Type = "Binary" }
        @{ Path = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"; Name = "ListviewAlphaSelect"; Value = 0 }
        @{ Path = "HKCU:\Control Panel\Desktop"; Name = "MenuShowDelay"; Value = "0"; Type = "String" }
        @{ Path = "HKCU:\Control Panel\Mouse"; Name = "MouseHoverTime"; Value = "0"; Type = "String" }
        @{ Path = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"; Name = "EnableTransparency"; Value = 0 }
        @{ Path = "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager"; Name = "SystemPaneSuggestionsEnabled"; Value = 0 }
        @{ Path = "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager"; Name = "SubscribedContent-338388Enabled"; Value = 0 }
        @{ Path = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Search"; Name = "SearchboxTaskbarMode"; Value = 1 }
        @{ Path = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"; Name = "Start_TrackDocs"; Value = 0 }
        @{ Path = "HKCU:\Software\Microsoft\Windows\CurrentVersion\PushNotifications"; Name = "NoTileApplicationNotification"; Value = 1 }
        @{ Path = "HKCU:\Software\Microsoft\Clipboard"; Name = "EnableClipboardHistory"; Value = 0 }
        @{ Path = "HKCU:\Software\Microsoft\Windows\CurrentVersion\CloudStore\Store\Cache\DefaultAccount"; Name = "ActivityHistoryEnabled"; Value = 0 }
        @{ Path = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Privacy"; Name = "TailoredExperiencesWithDiagnosticDataEnabled"; Value = 0 }
        @{ Path = "HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo"; Name = "Enabled"; Value = 0 }
        @{ Path = "HKCU:\Software\Microsoft\Siuf\Rules"; Name = "NumberOfSIUFInPeriod"; Value = 0 }
        @{ Path = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"; Name = "HideSCAMeetNow"; Value = 1 }
        @{ Path = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Feeds"; Name = "ShellFeedsTaskbarViewMode"; Value = 2 }
        @{ Path = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent"; Name = "DisableWindowsConsumerFeatures"; Value = 1 }
        @{ Path = "HKCU:\Control Panel\Sound"; Name = "Beep"; Value = "no"; Type = "String" }
        @{ Path = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer"; Name = "NoDriveTypeAutoRun"; Value = 255 }
        @{ Path = "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management"; Name = "ClearPageFileAtShutdown"; Value = 0 }
        @{ Path = "HKLM:\SYSTEM\CurrentControlSet\Control"; Name = "WaitToKillServiceTimeout"; Value = "2000"; Type = "String" }
        @{ Path = "HKCU:\Control Panel\Desktop"; Name = "HungAppTimeout"; Value = "1000"; Type = "String" }
        @{ Path = "HKCU:\Control Panel\Desktop"; Name = "AutoEndTasks"; Value = "1"; Type = "String" }
    )
    $Global:Orig.UxTweaks = @{}
    foreach ($t in $tweaks) {
        try {
            if (-not (Test-Path $t.Path)) { New-Item -Path $t.Path -Force | Out-Null }
            $existing = (Get-ItemProperty -Path $t.Path -Name $t.Name -ErrorAction SilentlyContinue).$($t.Name)
            $Global:Orig.UxTweaks["$($t.Path)|$($t.Name)"] = @{ Existed = ($null -ne $existing); Value = $existing }
            $type = if ($t.Type) { $t.Type } else { "DWord" }
            Set-ItemProperty -Path $t.Path -Name $t.Name -Value $t.Value -Type $type -ErrorAction SilentlyContinue
        } catch {}
    }
    Add-Log "Windows UX/Privacy tweaks applied" "success"
}

function Restore-WindowsUxTweaks {
    try {
        if (-not $Global:Orig.UxTweaks -or $Global:Orig.UxTweaks.Count -eq 0) {
            Add-Log "No original UX data found" "warn"
            return
        }
        foreach ($key in $Global:Orig.UxTweaks.Keys) {
            $parts = $key -split '\|'; $path = $parts[0]; $name = $parts[1]
            $info = $Global:Orig.UxTweaks[$key]
            try {
                if ($info.Existed) {
                    Set-ItemProperty -Path $path -Name $name -Value $info.Value -ErrorAction SilentlyContinue
                } else {
                    Remove-ItemProperty -Path $path -Name $name -ErrorAction SilentlyContinue
                }
            } catch {}
        }
        Add-Log "UX/Privacy tweaks restored" "success"
    } catch {}
}

function Disable-MiscFeatures {
    try {
        Get-ScheduledTask -TaskName "XblGameSaveTask" -ErrorAction SilentlyContinue | Disable-ScheduledTask -ErrorAction SilentlyContinue | Out-Null
        $Global:Orig.DoSvcStartType = (Get-Service -Name "DoSvc" -ErrorAction SilentlyContinue).StartType
        Get-Service -Name "DoSvc" -ErrorAction SilentlyContinue | Set-Service -StartupType Manual -ErrorAction SilentlyContinue
        powercfg /hibernate off 2>$null
        Disable-MMAgent -MemoryCompression -ErrorAction SilentlyContinue | Out-Null
        Add-Log "Hibernation killed / Delivery Optimization tuned" "success"
    } catch { Add-Log "Some misc tweaks failed" "warn" }
}

function Restore-MiscFeatures {
    try {
        powercfg /hibernate on 2>$null
        $startType = if ($Global:Orig.DoSvcStartType) { $Global:Orig.DoSvcStartType } else { 'Automatic' }
        Get-Service -Name "DoSvc" -ErrorAction SilentlyContinue | Set-Service -StartupType $startType -ErrorAction SilentlyContinue
        Get-ScheduledTask -TaskName "XblGameSaveTask" -ErrorAction SilentlyContinue | Enable-ScheduledTask -ErrorAction SilentlyContinue | Out-Null
        Enable-MMAgent -MemoryCompression -ErrorAction SilentlyContinue | Out-Null
        Add-Log "Hibernation restored / Delivery Optimization reverted" "success"
    } catch {}
}

function Invoke-NetworkReset {
    try {
        ipconfig /flushdns | Out-Null
        netsh winsock reset | Out-Null
        netsh int ip reset | Out-Null
        Add-Log "DNS cache / Winsock / TCP-IP stack reset (reboot to fully apply)" "success"
    } catch { Add-Log "Network stack reset failed" "warn" }
}

function Invoke-SystemRepair {
    try {
        Add-Log "Scanning system files (this can take several minutes, hang tight...)" "warn"
        Start-Process -FilePath "sfc.exe" -ArgumentList "/scannow" -WindowStyle Hidden -Wait
        Start-Process -FilePath "DISM.exe" -ArgumentList "/Online","/Cleanup-Image","/RestoreHealth" -WindowStyle Hidden -Wait
        Add-Log "System file scan (SFC / DISM) complete" "success"
    } catch { Add-Log "SFC/DISM failed or was skipped" "warn" }
}

function Optimize-Storage {
    try {
        $volumes = Get-Volume | Where-Object { $_.DriveType -eq 'Fixed' -and $_.DriveLetter }
        foreach ($vol in $volumes) {
            try {
                $partition = Get-Partition -DriveLetter $vol.DriveLetter -ErrorAction SilentlyContinue
                $physicalDisk = $null
                if ($partition) {
                    $physicalDisk = Get-PhysicalDisk -ErrorAction SilentlyContinue |
                        Where-Object { (Get-Disk -Number $partition.DiskNumber -ErrorAction SilentlyContinue).Path -eq $_.DeviceId } |
                        Select-Object -First 1
                }
                $mediaType = if ($physicalDisk) { $physicalDisk.MediaType } else { "Unknown" }

                if ($mediaType -eq "SSD") {
                    Optimize-Volume -DriveLetter $vol.DriveLetter -ReTrim -ErrorAction SilentlyContinue
                    Add-Log "TRIM executed on drive $($vol.DriveLetter): (SSD)" "success"
                } elseif ($mediaType -eq "HDD") {
                    Optimize-Volume -DriveLetter $vol.DriveLetter -Defrag -ErrorAction SilentlyContinue
                    Add-Log "Defragged drive $($vol.DriveLetter): (HDD)" "success"
                } else {
                    Add-Log "Skipped drive $($vol.DriveLetter): (unknown media type)" "warn"
                }
            } catch { Add-Log "Optimize failed on drive $($vol.DriveLetter):" "warn" }
        }
    } catch { Add-Log "Storage optimization failed" "warn" }
}

# =========================================================
# ADVANCED TWEAKS (registry / BCD / TCP global stack)
# =========================================================
function Set-NetworkThrottlingRegAdd {
    try {
        $p = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile"
        if (-not (Test-Path $p)) { New-Item -Path $p -Force | Out-Null }
        $Global:Orig.NetThrottleRegAdd = (Get-ItemProperty -Path $p -Name NetworkThrottlingIndex -ErrorAction SilentlyContinue).NetworkThrottlingIndex
        Start-Process -FilePath "reg.exe" -ArgumentList 'add','"HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile"','/v','NetworkThrottlingIndex','/t','REG_DWORD','/d','4294967295','/f' -WindowStyle Hidden -Wait
        Add-Log "NetworkThrottlingIndex -> MAX (0xFFFFFFFF) via reg.exe" "success"
    } catch { Add-Log "NetworkThrottlingIndex reg add failed" "warn" }
}

function Restore-NetworkThrottlingRegAdd {
    try {
        $p = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile"
        if ($null -ne $Global:Orig.NetThrottleRegAdd) {
            Set-ItemProperty -Path $p -Name NetworkThrottlingIndex -Value $Global:Orig.NetThrottleRegAdd -Type DWord -ErrorAction SilentlyContinue
        } else {
            Set-ItemProperty -Path $p -Name NetworkThrottlingIndex -Value 10 -Type DWord -ErrorAction SilentlyContinue
        }
        Add-Log "NetworkThrottlingIndex restored" "success"
    } catch {}
}

function Get-BcdValue($key) {
    try {
        $out = bcdedit /enum "{current}" 2>$null
        foreach ($line in $out) {
            if ($line -match "^\s*$key\s+(.+)$") { return $matches[1].Trim() }
        }
    } catch {}
    return $null
}

function Set-BcdTweaks {
    try {
        $Global:Orig.Bcd_useplatformtick   = Get-BcdValue "useplatformtick"
        $Global:Orig.Bcd_disabledynamictick = Get-BcdValue "disabledynamictick"
        $Global:Orig.Bcd_tscsyncpolicy     = Get-BcdValue "tscsyncpolicy"

        bcdedit /set useplatformtick yes | Out-Null
        bcdedit /set disabledynamictick yes | Out-Null
        bcdedit /set tscsyncpolicy Enhanced | Out-Null
        Add-Log "BCD timer tweaks applied (useplatformtick / disabledynamictick / tscsyncpolicy) — reboot required" "success"
    } catch { Add-Log "BCD timer tweaks failed" "warn" }
}

function Restore-BcdTweaks {
    try {
        if ($Global:Orig.Bcd_useplatformtick)    { bcdedit /set useplatformtick $Global:Orig.Bcd_useplatformtick | Out-Null }    else { bcdedit /deletevalue useplatformtick | Out-Null }
        if ($Global:Orig.Bcd_disabledynamictick) { bcdedit /set disabledynamictick $Global:Orig.Bcd_disabledynamictick | Out-Null } else { bcdedit /deletevalue disabledynamictick | Out-Null }
        if ($Global:Orig.Bcd_tscsyncpolicy)      { bcdedit /set tscsyncpolicy $Global:Orig.Bcd_tscsyncpolicy | Out-Null }        else { bcdedit /deletevalue tscsyncpolicy | Out-Null }
        Add-Log "BCD timer tweaks restored — reboot required" "success"
    } catch { Add-Log "BCD restore failed" "warn" }
}

function Set-TcpGlobalTweaks {
    # Applied in the exact order requested. Later entries for the same key win (e.g. autotuninglevel
    # ends up "normal", not "disabled" — that's expected from the source list).
    $commands = @(
        "int tcp set global autotuninglevel=disabled",
        "int tcp set global ecncapability=disabled",
        "int tcp set global timestamps=disabled",
        "int tcp set global rss=enabled",
        "int tcp set global rsc=disabled",
        "int tcp set global fastopen=enabled",
        "int tcp set heuristics disabled",
        "int tcp set global autotuninglevel=normal",
        "int tcp set global chimney=disabled",
        "int tcp set global ecncapability=disabled",
        "int tcp set global nonsackrttresiliency=disabled",
        "int tcp set global maxsynretransmissions=3",
        "int tcp set global fastopen=enabled",
        "int tcp set supplemental congestionprovider=ctcp"
    )
    $ok = 0; $fail = 0
    foreach ($c in $commands) {
        try {
            $p = Start-Process -FilePath "netsh.exe" -ArgumentList $c -WindowStyle Hidden -Wait -PassThru
            if ($p.ExitCode -eq 0) { $ok++ } else { $fail++ }
        } catch { $fail++ }
    }
    Add-Log "TCP global stack tuned ($ok applied, $fail skipped/unsupported)" "success"
}

function Restore-TcpGlobalTweaks {
    # Note: exact prior custom TCP values aren't captured (parsing localized netsh
    # output reliably isn't possible), so this reverts to stock Windows defaults instead.
    $commands = @(
        "int tcp set global autotuninglevel=normal",
        "int tcp set global ecncapability=default",
        "int tcp set global timestamps=default",
        "int tcp set global rss=enabled",
        "int tcp set global rsc=enabled",
        "int tcp set global fastopen=default",
        "int tcp set heuristics default",
        "int tcp set global chimney=automatic",
        "int tcp set global nonsackrttresiliency=disabled",
        "int tcp set global maxsynretransmissions=2",
        "int tcp set supplemental template=internet congestionprovider=default"
    )
    foreach ($c in $commands) {
        try { Start-Process -FilePath "netsh.exe" -ArgumentList $c -WindowStyle Hidden -Wait } catch {}
    }
    Add-Log "TCP global stack reverted to Windows defaults" "success"
}

function Set-KeyboardQueueAdvanced {
    try {
        $kp = "HKLM:\SYSTEM\CurrentControlSet\Services\kbdclass\Parameters"
        if (-not (Test-Path $kp)) { New-Item -Path $kp -Force | Out-Null }
        Set-ItemProperty -Path $kp -Name KeyboardDataQueueSize -Value 10 -Type DWord
        Add-Log "Keyboard Data Queue Size -> 10 (ultra-low latency)" "success"
    } catch { Add-Log "Keyboard queue tweak failed" "warn" }
}

function Set-NduServiceDisable {
    try {
        $p = "HKLM:\SYSTEM\CurrentControlSet\Services\Ndu"
        if (-not (Test-Path $p)) { New-Item -Path $p -Force | Out-Null }
        $Global:Orig.NduStart = (Get-ItemProperty -Path $p -Name Start -ErrorAction SilentlyContinue).Start
        Set-ItemProperty -Path $p -Name Start -Value 4 -Type DWord
        Add-Log "Ndu (Network Usage Monitor) driver -> Disabled" "success"
    } catch { Add-Log "Ndu driver tweak failed" "warn" }
}

function Restore-NduServiceDisable {
    try {
        $p = "HKLM:\SYSTEM\CurrentControlSet\Services\Ndu"
        $val = if ($null -ne $Global:Orig.NduStart) { $Global:Orig.NduStart } else { 2 }
        Set-ItemProperty -Path $p -Name Start -Value $val -Type DWord -ErrorAction SilentlyContinue
        Add-Log "Ndu driver restored" "success"
    } catch {}
}

# =========================================================
# STAGE -> STEP MAP
# =========================================================
function Get-TuningStages {
    return @(
        @{ Name = "POWER & PRIORITY"; Steps = @(
            @{ Text = "Power Plan -> High Performance"; Action = {
                try {
                    $schemeOutput = powercfg /GETACTIVESCHEME
                    if ($schemeOutput -match '([0-9a-fA-F\-]{36})') { $Global:Orig.PowerPlanGuid = $matches[1] }
                } catch {}
                powercfg /SETACTIVE SCHEME_MIN | Out-Null
                Add-Log "Power Plan -> High Performance" "success"
            }},
            @{ Text = "Win32PrioritySeparation -> 0x2E"; Action = {
                $p = "HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl"
                $Global:Orig.PrioritySep = (Get-ItemProperty -Path $p -Name Win32PrioritySeparation -ErrorAction SilentlyContinue).Win32PrioritySeparation
                Set-ItemProperty -Path $p -Name Win32PrioritySeparation -Value 0x2E -Type DWord
                Add-Log "Win32PrioritySeparation -> 0x2E" "success"
            }},
            @{ Text = "CPU Core Parking -> Disabled"; Action = {
                powercfg -setacvalueindex scheme_current sub_processor CPMINCORES 100 | Out-Null
                powercfg -setactive scheme_current | Out-Null
                Add-Log "CPU Core Parking -> Disabled" "success"
            }}
        )},
        @{ Name = "GAME MODE"; Steps = @(
            @{ Text = "Game DVR / Game Bar -> Killed"; Action = {
                $p = "HKCU:\System\GameConfigStore"
                if (-not (Test-Path $p)) { New-Item -Path $p -Force | Out-Null }
                $Global:Orig.GameDVR = (Get-ItemProperty -Path $p -Name GameDVR_Enabled -ErrorAction SilentlyContinue).GameDVR_Enabled
                Set-ItemProperty -Path $p -Name GameDVR_Enabled -Value 0 -Type DWord
                Add-Log "Game DVR / Game Bar -> Killed" "success"
            }},
            @{ Text = "Visual Effects -> Best Performance"; Action = {
                $p = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects"
                if (-not (Test-Path $p)) { New-Item -Path $p -Force | Out-Null }
                $Global:Orig.VisualFX = (Get-ItemProperty -Path $p -Name VisualFXSetting -ErrorAction SilentlyContinue).VisualFXSetting
                Set-ItemProperty -Path $p -Name VisualFXSetting -Value 2 -Type DWord
                Add-Log "Visual Effects -> Best Performance" "success"
            }},
            @{ Text = "Mouse/Keyboard Input Lag -> Reduced"; Action = {
                $mp = "HKLM:\SYSTEM\CurrentControlSet\Services\mouclass\Parameters"
                $kp = "HKLM:\SYSTEM\CurrentControlSet\Services\kbdclass\Parameters"
                if (-not (Test-Path $mp)) { New-Item -Path $mp -Force | Out-Null }
                if (-not (Test-Path $kp)) { New-Item -Path $kp -Force | Out-Null }
                $Global:Orig.MouseQ = (Get-ItemProperty -Path $mp -Name MouseDataQueueSize -ErrorAction SilentlyContinue).MouseDataQueueSize
                $Global:Orig.KbQ = (Get-ItemProperty -Path $kp -Name KeyboardDataQueueSize -ErrorAction SilentlyContinue).KeyboardDataQueueSize
                Set-ItemProperty -Path $mp -Name MouseDataQueueSize -Value 20 -Type DWord
                Set-ItemProperty -Path $kp -Name KeyboardDataQueueSize -Value 20 -Type DWord
                Add-Log "Mouse/Keyboard Input Lag -> Reduced" "success"
            }},
            @{ Text = "GPU Hardware Scheduling -> Enabled"; Action = {
                $p = "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers"
                $Global:Orig.HwSch = (Get-ItemProperty -Path $p -Name HwSchMode -ErrorAction SilentlyContinue).HwSchMode
                Set-ItemProperty -Path $p -Name HwSchMode -Value 2 -Type DWord
                Add-Log "GPU Hardware Scheduling -> Enabled (reboot required)" "success"
            }}
        )},
        @{ Name = "NETWORK TUNING"; Steps = @(
            @{ Text = "MMCSS: SystemResponsiveness / NetworkThrottling"; Action = {
                $p = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile"
                $Global:Orig.SysResp = (Get-ItemProperty -Path $p -Name SystemResponsiveness -ErrorAction SilentlyContinue).SystemResponsiveness
                $Global:Orig.NetThrottle = (Get-ItemProperty -Path $p -Name NetworkThrottlingIndex -ErrorAction SilentlyContinue).NetworkThrottlingIndex
                Set-ItemProperty -Path $p -Name SystemResponsiveness -Value 0 -Type DWord
                Set-ItemProperty -Path $p -Name NetworkThrottlingIndex -Value 0xffffffff -Type DWord
                Add-Log "MMCSS: SystemResponsiveness=0, NetworkThrottling -> Disabled" "success"
            }},
            @{ Text = "Nagle Algorithm -> Disabled (TCP Ack Frequency)"; Action = {
                $adapter = Get-ActiveAdapter
                if (-not $adapter) { Add-Log "No active adapter found, skipping Nagle tweak" "warn"; return }
                $guid = $adapter.InterfaceGuid.Trim('{','}')
                $ifPath = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\$guid"
                if (Test-Path $ifPath) {
                    $Global:Orig.NagleInterfaceGuid = $guid
                    $Global:Orig.TcpAckFrequency = (Get-ItemProperty -Path $ifPath -Name TcpAckFrequency -ErrorAction SilentlyContinue).TcpAckFrequency
                    $Global:Orig.TCPNoDelay = (Get-ItemProperty -Path $ifPath -Name TCPNoDelay -ErrorAction SilentlyContinue).TCPNoDelay
                    Set-ItemProperty -Path $ifPath -Name TcpAckFrequency -Value 1 -Type DWord -ErrorAction SilentlyContinue
                    Set-ItemProperty -Path $ifPath -Name TCPNoDelay -Value 1 -Type DWord -ErrorAction SilentlyContinue
                    Add-Log "Nagle Algorithm -> Disabled (on $($adapter.Name) only)" "success"
                } else {
                    Add-Log "No registry path found for this adapter, skipping Nagle tweak" "warn"
                }
            }},
            @{ Text = "DNS -> Cloudflare 1.1.1.1 / 1.0.0.1"; Action = {
                $adapter = Get-ActiveAdapter
                if ($adapter) {
                    $Global:Orig.DNSIndex = $adapter.ifIndex
                    $Global:Orig.DNS = (Get-DnsClientServerAddress -InterfaceIndex $adapter.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue).ServerAddresses
                    Set-DnsClientServerAddress -InterfaceIndex $adapter.ifIndex -ServerAddresses ("1.1.1.1","1.0.0.1")
                    Add-Log "DNS -> Cloudflare 1.1.1.1 / 1.0.0.1" "success"
                } else {
                    Add-Log "No active adapter found, skipping DNS override" "warn"
                }
            }},
            @{ Text = "Network Adapter Advanced Properties"; Action = { Set-NetworkAdapterTweaks }},
            @{ Text = "Reset Winsock / TCP-IP Stack / DNS Cache"; Action = { Invoke-NetworkReset }}
        )},
        @{ Name = "ADVANCED TWEAKS"; Steps = @(
            @{ Text = "Network Throttling -> Absolute Max (reg add)"; Action = { Set-NetworkThrottlingRegAdd }},
            @{ Text = "BCD Timer Tweaks (Platform Tick / TSC Sync)"; Action = { Set-BcdTweaks }},
            @{ Text = "TCP Global Stack Overhaul"; Action = { Set-TcpGlobalTweaks }},
            @{ Text = "Keyboard Queue Size -> 10"; Action = { Set-KeyboardQueueAdvanced }},
            @{ Text = "Ndu Network Usage Driver -> Disabled"; Action = { Set-NduServiceDisable }}
        )},
        @{ Name = "SERVICES"; Steps = @(
            @{ Text = "Disable unnecessary services"; Action = { Disable-OptionalServices }}
        )},
        @{ Name = "SYSTEM CLEANUP"; Steps = @(
            @{ Text = "Wipe Cache (Temp/Shader/Browser/FiveM/GTA)"; Action = { Clear-AllCaches }},
            @{ Text = "Optimize SSD/HDD"; Action = { Optimize-Storage }}
        )},
        @{ Name = "WINDOWS UX"; Steps = @(
            @{ Text = "Windows UX/Privacy Tweaks"; Action = { Set-WindowsUxTweaks }},
            @{ Text = "Disable Hibernation / Delivery Optimization"; Action = { Disable-MiscFeatures }}
        )},
        @{ Name = "SYSTEM REPAIR"; Steps = @(
            @{ Text = "System File Check (SFC / DISM)"; Action = { Invoke-SystemRepair }}
        )}
    )
}

function Get-ResetStages {
    return @(
        @{ Name = "POWER & PRIORITY"; Steps = @(
            @{ Text = "Restore original Power Plan"; Action = {
                if ($Global:Orig.PowerPlanGuid) {
                    powercfg /SETACTIVE $Global:Orig.PowerPlanGuid | Out-Null
                    Add-Log "Original Power Plan restored" "success"
                } else {
                    powercfg /SETACTIVE SCHEME_BALANCED | Out-Null
                    Add-Log "Original Power Plan not found -> defaulted to Balanced" "warn"
                }
            } },
            @{ Text = "Restore Priority Separation"; Action = {
                $val = if ($null -ne $Global:Orig.PrioritySep) { $Global:Orig.PrioritySep } else { 2 }
                Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl" -Name Win32PrioritySeparation -Value $val -Type DWord -ErrorAction SilentlyContinue
                Add-Log "Priority Separation restored" "success"
            } },
            @{ Text = "Restore CPU Core Parking"; Action = { powercfg -setacvalueindex scheme_current sub_processor CPMINCORES 5 | Out-Null; powercfg -setactive scheme_current | Out-Null; Add-Log "CPU Core Parking restored" "success" } }
        )},
        @{ Name = "GAME MODE"; Steps = @(
            @{ Text = "Restore Game DVR"; Action = {
                $val = if ($null -ne $Global:Orig.GameDVR) { $Global:Orig.GameDVR } else { 1 }
                Set-ItemProperty -Path "HKCU:\System\GameConfigStore" -Name GameDVR_Enabled -Value $val -Type DWord -ErrorAction SilentlyContinue
                Add-Log "Game DVR restored" "success"
            } },
            @{ Text = "Restore Visual Effects"; Action = {
                $val = if ($null -ne $Global:Orig.VisualFX) { $Global:Orig.VisualFX } else { 0 }
                Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" -Name VisualFXSetting -Value $val -Type DWord -ErrorAction SilentlyContinue
                Add-Log "Visual Effects restored" "success"
            } },
            @{ Text = "Restore Mouse/Keyboard Queue Size"; Action = {
                $mVal = if ($null -ne $Global:Orig.MouseQ) { $Global:Orig.MouseQ } else { 100 }
                $kVal = if ($null -ne $Global:Orig.KbQ) { $Global:Orig.KbQ } else { 100 }
                Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\mouclass\Parameters" -Name MouseDataQueueSize -Value $mVal -Type DWord -ErrorAction SilentlyContinue
                Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\kbdclass\Parameters" -Name KeyboardDataQueueSize -Value $kVal -Type DWord -ErrorAction SilentlyContinue
                Add-Log "Mouse/Keyboard Queue Size restored" "success"
            }},
            @{ Text = "Restore GPU Hardware Scheduling"; Action = {
                $val = if ($null -ne $Global:Orig.HwSch) { $Global:Orig.HwSch } else { 1 }
                Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" -Name HwSchMode -Value $val -Type DWord -ErrorAction SilentlyContinue
                Add-Log "GPU Hardware Scheduling restored (reboot required)" "success"
            } }
        )},
        @{ Name = "NETWORK TUNING"; Steps = @(
            @{ Text = "Restore MMCSS"; Action = {
                $p = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile"
                $sVal = if ($null -ne $Global:Orig.SysResp) { $Global:Orig.SysResp } else { 20 }
                $nVal = if ($null -ne $Global:Orig.NetThrottle) { $Global:Orig.NetThrottle } else { 10 }
                Set-ItemProperty -Path $p -Name SystemResponsiveness -Value $sVal -Type DWord -ErrorAction SilentlyContinue
                Set-ItemProperty -Path $p -Name NetworkThrottlingIndex -Value $nVal -Type DWord -ErrorAction SilentlyContinue
                Add-Log "MMCSS restored" "success"
            }},
            @{ Text = "Restore TCP Ack/NoDelay"; Action = {
                if ($Global:Orig.NagleInterfaceGuid) {
                    $ifPath = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\$($Global:Orig.NagleInterfaceGuid)"
                    if (Test-Path $ifPath) {
                        if ($null -ne $Global:Orig.TcpAckFrequency) {
                            Set-ItemProperty -Path $ifPath -Name TcpAckFrequency -Value $Global:Orig.TcpAckFrequency -Type DWord -ErrorAction SilentlyContinue
                        } else {
                            Remove-ItemProperty -Path $ifPath -Name TcpAckFrequency -ErrorAction SilentlyContinue
                        }
                        if ($null -ne $Global:Orig.TCPNoDelay) {
                            Set-ItemProperty -Path $ifPath -Name TCPNoDelay -Value $Global:Orig.TCPNoDelay -Type DWord -ErrorAction SilentlyContinue
                        } else {
                            Remove-ItemProperty -Path $ifPath -Name TCPNoDelay -ErrorAction SilentlyContinue
                        }
                    }
                }
                Add-Log "TCP Ack/NoDelay restored" "success"
            }},
            @{ Text = "Restore DNS -> Automatic (DHCP)"; Action = {
                if ($Global:Orig.DNSIndex) {
                    Set-DnsClientServerAddress -InterfaceIndex $Global:Orig.DNSIndex -ResetServerAddresses -ErrorAction SilentlyContinue
                    Add-Log "DNS reverted to automatic (DHCP)" "success"
                } else {
                    Add-Log "No original DNS data found" "warn"
                }
            }},
            @{ Text = "Restore Network Adapter Properties"; Action = { Restore-NetworkAdapterTweaks }}
        )},
        @{ Name = "ADVANCED TWEAKS"; Steps = @(
            @{ Text = "Restore Network Throttling"; Action = { Restore-NetworkThrottlingRegAdd }},
            @{ Text = "Restore BCD Timer Settings"; Action = { Restore-BcdTweaks }},
            @{ Text = "Restore TCP Global Stack (Windows defaults)"; Action = { Restore-TcpGlobalTweaks }},
            @{ Text = "Restore Ndu Driver"; Action = { Restore-NduServiceDisable }}
        )},
        @{ Name = "SERVICES"; Steps = @(
            @{ Text = "Restore disabled services"; Action = { Restore-OptionalServices }}
        )},
        @{ Name = "WINDOWS UX"; Steps = @(
            @{ Text = "Restore Windows UX/Privacy"; Action = { Restore-WindowsUxTweaks }},
            @{ Text = "Restore Hibernation"; Action = { Restore-MiscFeatures }}
        )}
    )
}

# =========================================================
# RUN / RESTORE / CLEAR / EXIT
# =========================================================
function Invoke-StageRun($stages, $doneTitle) {
    $Global:IsRunning = $true
    $BtnRun.IsEnabled = $false
    $BtnRestore.IsEnabled = $false
    $BtnClear.IsEnabled = $false
    Reset-AllStagesVisual
    Set-Status "RUNNING" "#FFFFFF"

    $allSteps = @()
    foreach ($st in $stages) {
        foreach ($sp in $st.Steps) { $allSteps += @{ Stage = $st.Name; Text = $sp.Text; Action = $sp.Action } }
    }
    $total = $allSteps.Count
    $idx = 0
    $currentStage = ""

    foreach ($step in $allSteps) {
        if ($step.Stage -ne $currentStage) {
            if ($currentStage -ne "") { Set-StageVisual $currentStage 'done' }
            $currentStage = $step.Stage
            Set-StageVisual $currentStage 'active'
            Add-Log "── $currentStage ──" "title"
        }
        $TxtCurrentTask.Text = $step.Text
        Refresh-UI
        try { & $step.Action } catch { Add-Log "Failed: $($step.Text) — $($_.Exception.Message)" "warn" }
        $idx++
        Set-Progress $idx $total
        Refresh-UI
    }
    if ($currentStage -ne "") { Set-StageVisual $currentStage 'done' }

    $TxtCurrentTask.Text = "$doneTitle — reboot recommended to fully apply changes"
    Add-Log "$doneTitle 100%" "title"
    Set-Status "READY" "#3ddc84"
    Play-CompletionChime
    $Global:IsRunning = $false
    $BtnRun.IsEnabled = $true
    $BtnRestore.IsEnabled = $true
    $BtnClear.IsEnabled = $true
}

$BtnRun.Add_Click({
    if ($Global:IsRunning) { return }
    Invoke-StageRun (Get-TuningStages) "SETTING SOFT complete"
})

$BtnRestore.Add_Click({
    if ($Global:IsRunning) { return }
    $confirm = [System.Windows.MessageBox]::Show(
        "Roll the system back to its pre-SETTING SOFT state?",
        "Confirm Restore",
        [System.Windows.MessageBoxButton]::YesNo,
        [System.Windows.MessageBoxImage]::Question
    )
    if ($confirm -eq [System.Windows.MessageBoxResult]::Yes) {
        Invoke-StageRun (Get-ResetStages) "Restore complete"
    }
})

$BtnClear.Add_Click({
    if ($Global:IsRunning) { return }
    $ListLog.Items.Clear()
    $TxtCurrentTask.Text = "Waiting to start..."
    Set-Progress 0 1
    Reset-AllStagesVisual
    Add-Log "Log cleared"
})

$window.Add_Closed({ $timer.Stop() })
$window.ShowDialog() | Out-Null