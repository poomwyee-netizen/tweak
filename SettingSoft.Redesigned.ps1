#requires -Version 5.1
<#
    SETTING SOFT - System Tuning Console (Redesigned UI)
    Fixed for Windows PowerShell 5.1 compatibility.

    Run as Administrator:
      powershell -ExecutionPolicy Bypass -File .\SettingSoft.Redesigned.ps1
#>

$ErrorActionPreference = 'Continue'

function Test-IsAdmin {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

if (-not (Test-IsAdmin)) {
    try {
        $scriptPath = if ($PSCommandPath) { $PSCommandPath } else { $MyInvocation.MyCommand.Path }
        Start-Process -FilePath powershell.exe -ArgumentList @(
            '-NoProfile',
            '-ExecutionPolicy', 'Bypass',
            '-File', "`"$scriptPath`""
        ) -Verb RunAs
        exit
    } catch {
        Write-Warning 'Could not elevate to Administrator. Some tweaks will be skipped.'
    }
}

Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase

$Global:IsAdmin = Test-IsAdmin
$Global:IsRunning = $false
$Global:Orig = @{}

function Convert-Brush($color) {
    return [System.Windows.Media.BrushConverter]::new().ConvertFromString($color)
}

function Get-RegSnapshot($Path, $Name) {
    try {
        $prop = Get-ItemProperty -Path $Path -Name $Name -ErrorAction SilentlyContinue
        if ($null -ne $prop -and $prop.PSObject.Properties.Name -contains $Name) {
            return @{ Existed = $true; Value = $prop.$Name }
        }
    } catch {}
    return @{ Existed = $false; Value = $null }
}

function Save-RegSnapshot($Bucket, $Path, $Name) {
    if (-not $Global:Orig.ContainsKey($Bucket)) { $Global:Orig[$Bucket] = @{} }
    $Global:Orig[$Bucket]["$Path|$Name"] = Get-RegSnapshot $Path $Name
}

function Set-RegValue {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][string]$Name,
        [Parameter(Mandatory = $true)]$Value,
        [ValidateSet('String','ExpandString','Binary','DWord','QWord','MultiString')]
        [string]$Kind = 'DWord'
    )

    if (-not (Test-Path $Path)) {
        New-Item -Path $Path -Force | Out-Null
    }

    # Windows PowerShell 5.1 Set-ItemProperty does not support -Type.
    New-ItemProperty -Path $Path -Name $Name -Value $Value -PropertyType $Kind -Force | Out-Null
}

function Restore-RegBucket($Bucket, $DefaultMap) {
    if (-not $Global:Orig.ContainsKey($Bucket) -or $Global:Orig[$Bucket].Count -eq 0) {
        return $false
    }

    foreach ($key in $Global:Orig[$Bucket].Keys) {
        $parts = $key -split '\|', 2
        $path = $parts[0]
        $name = $parts[1]
        $snap = $Global:Orig[$Bucket][$key]
        try {
            if ($snap.Existed) {
                Set-ItemProperty -Path $path -Name $name -Value $snap.Value -ErrorAction SilentlyContinue
            } else {
                Remove-ItemProperty -Path $path -Name $name -ErrorAction SilentlyContinue
            }
        } catch {}
    }
    return $true
}

[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="SETTING SOFT" Height="770" Width="1240"
        WindowStartupLocation="CenterScreen"
        Background="Transparent" FontFamily="Consolas"
        WindowStyle="None" AllowsTransparency="True" ResizeMode="CanMinimize">

  <Window.Resources>

    <DropShadowEffect x:Key="CardShadow" Color="#000000" BlurRadius="18" ShadowDepth="3" Opacity="0.35" Direction="270"/>
    <DropShadowEffect x:Key="AccentGlow" Color="#2F8CFF" BlurRadius="14" ShadowDepth="0" Opacity="0.55"/>

    <Style x:Key="BtnPrimary" TargetType="Button">
      <Setter Property="Foreground" Value="White"/>
      <Setter Property="FontFamily" Value="Segoe UI"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="BorderThickness" Value="0"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="bg" CornerRadius="9">
              <Border.Background>
                <LinearGradientBrush StartPoint="0,0" EndPoint="0,1">
                  <GradientStop Color="#4FA0FF" Offset="0"/>
                  <GradientStop Color="#2F7BEE" Offset="1"/>
                </LinearGradientBrush>
              </Border.Background>
              <Border.Effect>
                <DropShadowEffect Color="#2F8CFF" BlurRadius="16" ShadowDepth="2" Opacity="0.45"/>
              </Border.Effect>
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="bg" Property="Opacity" Value="0.88"/>
              </Trigger>
              <Trigger Property="IsPressed" Value="True">
                <Setter TargetName="bg" Property="Opacity" Value="0.7"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <Style x:Key="BtnSecondary" TargetType="Button">
      <Setter Property="Background" Value="#11151D"/>
      <Setter Property="Foreground" Value="#E7EAF0"/>
      <Setter Property="FontFamily" Value="Segoe UI"/>
      <Setter Property="BorderBrush" Value="#262D3A"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="bg" CornerRadius="8" Background="{TemplateBinding Background}"
                    BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="bg" Property="Background" Value="#171C26"/>
                <Setter TargetName="bg" Property="BorderBrush" Value="#3A465C"/>
              </Trigger>
              <Trigger Property="IsPressed" Value="True">
                <Setter TargetName="bg" Property="Background" Value="#0B0E13"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <Style x:Key="BtnIcon" TargetType="Button">
      <Setter Property="Background" Value="Transparent"/>
      <Setter Property="Foreground" Value="#8a8fa0"/>
      <Setter Property="BorderThickness" Value="0"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="bg" CornerRadius="6" Background="{TemplateBinding Background}">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="bg" Property="Background" Value="#1A2029"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <Style x:Key="ToggleSwitch" TargetType="CheckBox">
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="CheckBox">
            <Grid>
              <Border x:Name="Track" Width="42" Height="22" CornerRadius="11"
                      Background="#232A36" BorderBrush="#2E3646" BorderThickness="1"/>
              <Ellipse x:Name="Thumb" Width="16" Height="16" Fill="#9AA3B2"
                       HorizontalAlignment="Left" VerticalAlignment="Center" Margin="3,0,0,0"/>
            </Grid>
            <ControlTemplate.Triggers>
              <Trigger Property="IsChecked" Value="True">
                <Setter TargetName="Track" Property="Background">
                  <Setter.Value>
                    <LinearGradientBrush StartPoint="0,0" EndPoint="1,0">
                      <GradientStop Color="#2F8CFF" Offset="0"/>
                      <GradientStop Color="#57B7FF" Offset="1"/>
                    </LinearGradientBrush>
                  </Setter.Value>
                </Setter>
                <Setter TargetName="Track" Property="BorderBrush" Value="#2F8CFF"/>
                <Setter TargetName="Thumb" Property="Fill" Value="#FFFFFF"/>
                <Setter TargetName="Thumb" Property="Margin" Value="23,0,0,0"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <Style TargetType="ScrollBar">
      <Setter Property="Width" Value="10"/>
      <Setter Property="Background" Value="Transparent"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="ScrollBar">
            <Grid>
              <Border Background="#10141B" CornerRadius="5"/>
              <Track x:Name="PART_Track" IsDirectionReversed="True">
                <Track.DecreaseRepeatButton>
                  <RepeatButton Command="ScrollBar.PageUpCommand" Opacity="0" Background="Transparent" BorderThickness="0" Focusable="False"/>
                </Track.DecreaseRepeatButton>
                <Track.IncreaseRepeatButton>
                  <RepeatButton Command="ScrollBar.PageDownCommand" Opacity="0" Background="Transparent" BorderThickness="0" Focusable="False"/>
                </Track.IncreaseRepeatButton>
                <Track.Thumb>
                  <Thumb>
                    <Thumb.Template>
                      <ControlTemplate TargetType="Thumb">
                        <Border x:Name="ThumbBody" CornerRadius="5" Width="6" MinHeight="30" HorizontalAlignment="Center">
                          <Border.Background>
                            <LinearGradientBrush StartPoint="0,0" EndPoint="1,0">
                              <GradientStop Color="#3A7FD6" Offset="0"/>
                              <GradientStop Color="#2F8CFF" Offset="1"/>
                            </LinearGradientBrush>
                          </Border.Background>
                        </Border>
                        <ControlTemplate.Triggers>
                          <Trigger Property="IsMouseOver" Value="True">
                            <Setter TargetName="ThumbBody" Property="Width" Value="8"/>
                          </Trigger>
                        </ControlTemplate.Triggers>
                      </ControlTemplate>
                    </Thumb.Template>
                  </Thumb>
                </Track.Thumb>
              </Track>
            </Grid>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

  </Window.Resources>

  <Border BorderBrush="#20263133" BorderThickness="1.2" CornerRadius="12">
    <Border.Background>
      <LinearGradientBrush StartPoint="0,0" EndPoint="0,1">
        <GradientStop Color="#0A0D13" Offset="0"/>
        <GradientStop Color="#06070B" Offset="1"/>
      </LinearGradientBrush>
    </Border.Background>
    <Border.Effect>
      <DropShadowEffect Color="#2F8CFF" BlurRadius="36" ShadowDepth="0" Opacity="0.16"/>
    </Border.Effect>
    <Grid>
      <Grid.RowDefinitions>
        <RowDefinition Height="54"/>
        <RowDefinition Height="*"/>
      </Grid.RowDefinitions>

      <Grid Grid.Row="0" Margin="20,0,14,0" x:Name="TopBar">
        <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
          <Border Width="8" Height="8" CornerRadius="4" Margin="0,0,10,0" Background="#2F8CFF">
            <Border.Effect>
              <DropShadowEffect Color="#2F8CFF" BlurRadius="10" ShadowDepth="0" Opacity="0.9"/>
            </Border.Effect>
          </Border>
          <TextBlock Text="SETTING" FontSize="16" FontWeight="Bold" Foreground="White" VerticalAlignment="Center" FontFamily="Segoe UI"/>
          <TextBlock Text=" SOFT" FontSize="16" FontWeight="Bold" Foreground="#4FA0FF" VerticalAlignment="Center" FontFamily="Segoe UI"/>
        </StackPanel>
        <StackPanel Orientation="Horizontal" HorizontalAlignment="Right" VerticalAlignment="Center">
          <Border Background="#11151D" CornerRadius="20" Padding="12,5" Margin="0,0,14,0" BorderBrush="#262D3A" BorderThickness="1">
            <StackPanel Orientation="Horizontal">
              <TextBlock x:Name="StatusDot" Text="●" Foreground="#3ddc84" FontSize="10" VerticalAlignment="Center" Margin="0,0,7,0" FontFamily="Segoe UI"/>
              <TextBlock x:Name="StatusText" Text="READY" Foreground="#dadada" FontSize="11" FontWeight="Bold" VerticalAlignment="Center" FontFamily="Segoe UI"/>
            </StackPanel>
          </Border>
          <Button x:Name="BtnMin" Content="-" Width="30" Height="30" Style="{StaticResource BtnIcon}" Margin="0,0,2,0" FontFamily="Segoe UI" FontSize="14"/>
          <Button x:Name="BtnClose" Content="X" Width="30" Height="30" Style="{StaticResource BtnIcon}" FontFamily="Segoe UI" FontSize="12"/>
        </StackPanel>
      </Grid>

      <Grid Grid.Row="1" Margin="16,0,16,16">
        <Grid.ColumnDefinitions>
          <ColumnDefinition Width="265"/>
          <ColumnDefinition Width="14"/>
          <ColumnDefinition Width="*"/>
        </Grid.ColumnDefinitions>

        <Border Grid.Column="0" Background="#0C0F15" CornerRadius="10" BorderBrush="#1D2330" BorderThickness="1" Padding="14" Effect="{StaticResource CardShadow}">
          <DockPanel>
            <StackPanel DockPanel.Dock="Top" Orientation="Horizontal" Margin="0,0,0,12">
              <Border Width="3" Height="12" CornerRadius="2" Background="#2F8CFF" Margin="0,0,8,0"/>
              <TextBlock Text="STAGES" Foreground="#FFFFFF" FontSize="11" FontWeight="Bold" FontFamily="Segoe UI"/>
            </StackPanel>

            <StackPanel DockPanel.Dock="Bottom">
              <Border Height="1" Background="#1D2330" Margin="0,10,0,10"/>
              <TextBlock Text="PROGRESS" Foreground="#6B7280" FontSize="10" FontWeight="Bold" Margin="0,0,0,6" FontFamily="Segoe UI"/>
              <Grid Margin="0,0,0,4">
                <Border Background="#11151D" CornerRadius="6" Height="10" BorderBrush="#1D2330" BorderThickness="1">
                  <Border x:Name="ProgressFill" CornerRadius="6" HorizontalAlignment="Left" Width="0">
                    <Border.Background>
                      <LinearGradientBrush StartPoint="0,0" EndPoint="1,0">
                        <GradientStop Color="#2F8CFF" Offset="0"/>
                        <GradientStop Color="#7FD1FF" Offset="1"/>
                      </LinearGradientBrush>
                    </Border.Background>
                  </Border>
                </Border>
              </Grid>
              <TextBlock x:Name="ProgressPercent" Text="0%" Foreground="#8a8a90" FontSize="10" Margin="0,4,0,14" FontFamily="Segoe UI"/>

              <Grid Margin="0,0,0,8">
                <Grid.ColumnDefinitions>
                  <ColumnDefinition Width="*"/>
                  <ColumnDefinition Width="8"/>
                  <ColumnDefinition Width="104"/>
                </Grid.ColumnDefinitions>
                <Button x:Name="BtnRun" Grid.Column="0" Content="RUN SELECTED" Height="46" FontSize="12.5" FontWeight="Bold" Style="{StaticResource BtnPrimary}" FontFamily="Segoe UI"/>
                <Button x:Name="BtnDisableAll" Grid.Column="2" Content="DISABLE ALL" Height="46" FontSize="9.5" FontWeight="Bold" Style="{StaticResource BtnSecondary}" FontFamily="Segoe UI"/>
              </Grid>
              <Button x:Name="BtnRestore" Content="RESTORE ORIGINAL" Height="38" FontSize="11.5" FontWeight="Bold" Style="{StaticResource BtnSecondary}" Margin="0,0,0,8" FontFamily="Segoe UI"/>
              <Button x:Name="BtnDiscord" Content="JOIN DISCORD" Height="36" FontSize="11.5" FontWeight="Bold" Style="{StaticResource BtnSecondary}" BorderBrush="#5865F2" Margin="0,0,0,8" FontFamily="Segoe UI"/>

              <Grid>
                <Grid.ColumnDefinitions>
                  <ColumnDefinition Width="*"/>
                  <ColumnDefinition Width="8"/>
                  <ColumnDefinition Width="*"/>
                </Grid.ColumnDefinitions>
                <Button x:Name="BtnClear" Grid.Column="0" Content="CLEAR" Height="38" FontSize="11" FontWeight="Bold" Style="{StaticResource BtnSecondary}" FontFamily="Segoe UI"/>
                <Button x:Name="BtnExit" Grid.Column="2" Content="EXIT" Height="38" FontSize="11" FontWeight="Bold" Style="{StaticResource BtnSecondary}" FontFamily="Segoe UI"/>
              </Grid>
            </StackPanel>

            <ScrollViewer VerticalScrollBarVisibility="Auto">
              <StackPanel x:Name="StagesPanel"/>
            </ScrollViewer>
          </DockPanel>
        </Border>

        <Grid Grid.Column="2">
          <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="14"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="14"/>
            <RowDefinition Height="90"/>
          </Grid.RowDefinitions>

          <Border Grid.Row="0" Background="#0C0F15" CornerRadius="10" BorderBrush="#1D2330" BorderThickness="1" Padding="16,13" Effect="{StaticResource CardShadow}">
            <StackPanel>
              <StackPanel Orientation="Horizontal" Margin="0,0,0,12">
                <Border Width="3" Height="12" CornerRadius="2" Background="#2F8CFF" Margin="0,0,8,0"/>
                <TextBlock Text="SYSTEM INFO" Foreground="#FFFFFF" FontSize="11" FontWeight="Bold" FontFamily="Segoe UI"/>
              </StackPanel>
              <UniformGrid Rows="1" Columns="4">
                <StackPanel Margin="0,0,10,0">
                  <TextBlock Text="OS" Foreground="#6B7280" FontSize="9" FontFamily="Segoe UI"/>
                  <TextBlock x:Name="TxtOS" Text="-" Foreground="#EDEDED" FontSize="11.5" Margin="0,3,0,0" TextWrapping="Wrap"/>
                </StackPanel>
                <StackPanel Margin="0,0,10,0">
                  <TextBlock Text="CPU" Foreground="#6B7280" FontSize="9" FontFamily="Segoe UI"/>
                  <TextBlock x:Name="TxtCPU" Text="-" Foreground="#EDEDED" FontSize="11.5" Margin="0,3,0,0" TextWrapping="Wrap"/>
                </StackPanel>
                <StackPanel Margin="0,0,10,0">
                  <TextBlock Text="RAM" Foreground="#6B7280" FontSize="9" FontFamily="Segoe UI"/>
                  <TextBlock x:Name="TxtRAM" Text="-" Foreground="#EDEDED" FontSize="11.5" Margin="0,3,0,0"/>
                </StackPanel>
                <StackPanel>
                  <TextBlock Text="NET" Foreground="#6B7280" FontSize="9" FontFamily="Segoe UI"/>
                  <TextBlock x:Name="TxtNET" Text="-" Foreground="#EDEDED" FontSize="11.5" Margin="0,3,0,0"/>
                </StackPanel>
              </UniformGrid>
            </StackPanel>
          </Border>

          <Grid Grid.Row="2">
            <Grid.ColumnDefinitions>
              <ColumnDefinition Width="370"/>
              <ColumnDefinition Width="14"/>
              <ColumnDefinition Width="*"/>
            </Grid.ColumnDefinitions>

            <Border Grid.Column="0" Background="#0C0F15" CornerRadius="10" BorderBrush="#1D2330" BorderThickness="1" Padding="16,13" Effect="{StaticResource CardShadow}">
              <DockPanel>
                <StackPanel DockPanel.Dock="Top" Margin="0,0,0,10">
                  <StackPanel Orientation="Horizontal" Margin="0,0,0,10">
                    <Border Width="3" Height="12" CornerRadius="2" Background="#2F8CFF" Margin="0,0,8,0"/>
                    <TextBlock Text="STAGE INSPECTOR" Foreground="#FFFFFF" FontSize="11" FontWeight="Bold" FontFamily="Segoe UI"/>
                  </StackPanel>
                  <TextBlock x:Name="TxtStageTitle" Text="Select a stage" Foreground="#EDEDED" FontSize="19" FontWeight="Bold" Margin="0,0,0,4" FontFamily="Segoe UI"/>
                  <TextBlock x:Name="TxtStageSummary" Text="Click a stage on the left to inspect its tweaks and choose what to run." Foreground="#8a8a90" FontSize="12" TextWrapping="Wrap" FontFamily="Segoe UI"/>
                </StackPanel>
                <ScrollViewer VerticalScrollBarVisibility="Auto">
                  <StackPanel x:Name="OptionsPanel"/>
                </ScrollViewer>
              </DockPanel>
            </Border>

            <Border Grid.Column="2" Background="#0C0F15" CornerRadius="10" BorderBrush="#1D2330" BorderThickness="1" Padding="16,13" Effect="{StaticResource CardShadow}">
              <DockPanel>
                <StackPanel DockPanel.Dock="Top" Orientation="Horizontal" Margin="0,0,0,10">
                  <Border Width="3" Height="12" CornerRadius="2" Background="#2F8CFF" Margin="0,0,8,0"/>
                  <TextBlock Text="OUTPUT LOG" Foreground="#FFFFFF" FontSize="11" FontWeight="Bold" FontFamily="Segoe UI"/>
                </StackPanel>
                <ListBox x:Name="ListLog" Background="Transparent" BorderThickness="0" Foreground="#c8c8ce" FontFamily="Consolas" FontSize="12.3"/>
              </DockPanel>
            </Border>
          </Grid>

          <Border Grid.Row="4" Background="#0C0F15" CornerRadius="10" BorderBrush="#1D2330" BorderThickness="1" Padding="16,11" Effect="{StaticResource CardShadow}">
            <StackPanel>
              <StackPanel Orientation="Horizontal" Margin="0,0,0,8">
                <Border Width="3" Height="12" CornerRadius="2" Background="#2F8CFF" Margin="0,0,8,0"/>
                <TextBlock Text="CURRENT TASK" Foreground="#FFFFFF" FontSize="11" FontWeight="Bold" FontFamily="Segoe UI"/>
              </StackPanel>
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

$TopBar          = $window.FindName('TopBar')
$BtnMin          = $window.FindName('BtnMin')
$BtnClose        = $window.FindName('BtnClose')
$StatusDot       = $window.FindName('StatusDot')
$StatusText      = $window.FindName('StatusText')
$StagesPanel     = $window.FindName('StagesPanel')
$ProgressFill    = $window.FindName('ProgressFill')
$ProgressPercent = $window.FindName('ProgressPercent')
$BtnRun          = $window.FindName('BtnRun')
$BtnDisableAll   = $window.FindName('BtnDisableAll')
$BtnRestore      = $window.FindName('BtnRestore')
$BtnDiscord      = $window.FindName('BtnDiscord')
$BtnClear        = $window.FindName('BtnClear')
$BtnExit         = $window.FindName('BtnExit')
$TxtOS           = $window.FindName('TxtOS')
$TxtCPU          = $window.FindName('TxtCPU')
$TxtRAM          = $window.FindName('TxtRAM')
$TxtNET          = $window.FindName('TxtNET')
$TxtStageTitle   = $window.FindName('TxtStageTitle')
$TxtStageSummary = $window.FindName('TxtStageSummary')
$OptionsPanel    = $window.FindName('OptionsPanel')
$ListLog         = $window.FindName('ListLog')
$TxtCurrentTask  = $window.FindName('TxtCurrentTask')

$Global:ToggleSwitchStyle = $window.FindResource('ToggleSwitch')

$TopBar.Add_MouseLeftButtonDown({ try { $window.DragMove() } catch {} })
$BtnMin.Add_Click({ $window.WindowState = 'Minimized' })
$BtnClose.Add_Click({ $window.Close() })
$BtnExit.Add_Click({ $window.Close() })
$BtnDiscord.Add_Click({
    try { Start-Process 'https://discord.gg/Xs4wrXVXj' } catch { Add-Log 'Could not open Discord link' 'warn' }
})

$Global:StageDefs = @(
    @{ Name = 'POWER & PRIORITY'; Icon = 'PWR'; Summary = 'Power plan, CPU parking, and foreground process priority tweaks.' },
    @{ Name = 'GAME MODE'; Icon = 'GM'; Summary = 'Gaming-focused Windows tweaks for DVR, visual effects, input queue, and GPU scheduling.' },
    @{ Name = 'NETWORK TUNING'; Icon = 'NET'; Summary = 'Adapter, DNS, Nagle, MMCSS, and TCP/IP reset options for lower network overhead.' },
    @{ Name = 'ADVANCED TWEAKS'; Icon = 'ADV'; Summary = 'Low-level timer, TCP global, keyboard queue, and Ndu driver changes. Reboot recommended.' },
    @{ Name = 'SERVICES'; Icon = 'SVC'; Summary = 'Optional Windows services that can be disabled and restored during this session.' },
    @{ Name = 'SYSTEM CLEANUP'; Icon = 'CLN'; Summary = 'Temporary files, shader/browser caches, game caches, and storage optimization.' },
    @{ Name = 'WINDOWS UX'; Icon = 'UX'; Summary = 'Interface, privacy, hibernation, and background delivery optimization tweaks.' }
)

$Global:Palette = @{
    PendingBg     = '#10141B'
    PendingBorder = '#1D2330'
    PendingText   = '#6B7280'
    PendingIconBg = '#1B212B'
    PendingIconFg = '#8B93A1'
    ActiveBg      = '#13233B'
    ActiveBorder  = '#2F8CFF'
    ActiveText    = '#EAF3FF'
    ActiveIconBg  = '#2F8CFF'
    ActiveIconFg  = '#FFFFFF'
    DoneBg        = '#0E1A15'
    DoneBorder    = '#33D17A'
    DoneText      = '#33D17A'
    DoneIconBg    = '#33D17A'
    DoneIconFg    = '#062013'
}

$Global:StageBorders = @{}
$Global:StageTexts = @{}
$Global:StageIcons = @{}
$Global:StageIconBorders = @{}
$Global:SelectedStage = 'POWER & PRIORITY'
$Global:OptionChecks = @{}
$Global:StageSummary = @{}

foreach ($s in $Global:StageDefs) {
    $Global:StageSummary[$s.Name] = $s.Summary
    $border = New-Object System.Windows.Controls.Border
    $border.CornerRadius = 8
    $border.Padding = '10,9'
    $border.Margin = '0,0,0,6'
    $border.Background = Convert-Brush $Global:Palette.PendingBg
    $border.BorderThickness = 1
    $border.BorderBrush = Convert-Brush $Global:Palette.PendingBorder
    $border.Cursor = 'Hand'

    $panel = New-Object System.Windows.Controls.StackPanel
    $panel.Orientation = 'Horizontal'

    $iconBorder = New-Object System.Windows.Controls.Border
    $iconBorder.Width = 26
    $iconBorder.Height = 26
    $iconBorder.CornerRadius = 6
    $iconBorder.Margin = '0,0,10,0'
    $iconBorder.Background = Convert-Brush $Global:Palette.PendingIconBg

    $icon = New-Object System.Windows.Controls.TextBlock
    $icon.Text = $s.Icon
    $icon.FontSize = 9
    $icon.FontWeight = 'Bold'
    $icon.HorizontalAlignment = 'Center'
    $icon.VerticalAlignment = 'Center'
    $icon.Foreground = Convert-Brush $Global:Palette.PendingIconFg
    $icon.FontFamily = 'Segoe UI'
    $iconBorder.Child = $icon

    $text = New-Object System.Windows.Controls.TextBlock
    $text.Text = $s.Name
    $text.FontSize = 11
    $text.FontWeight = 'Bold'
    $text.VerticalAlignment = 'Center'
    $text.Foreground = Convert-Brush $Global:Palette.PendingText
    $text.FontFamily = 'Segoe UI'

    [void]$panel.Children.Add($iconBorder)
    [void]$panel.Children.Add($text)
    $border.Child = $panel
    $stageName = $s.Name
    $border.Add_MouseLeftButtonDown({
        Select-Stage $stageName
    }.GetNewClosure())
    [void]$StagesPanel.Children.Add($border)

    $Global:StageBorders[$s.Name] = $border
    $Global:StageTexts[$s.Name] = $text
    $Global:StageIcons[$s.Name] = $icon
    $Global:StageIconBorders[$s.Name] = $iconBorder
}

function Set-StageVisual($Name, $Status) {
    if (-not $Global:StageBorders.ContainsKey($Name)) { return }
    $border = $Global:StageBorders[$Name]
    $text = $Global:StageTexts[$Name]
    $icon = $Global:StageIcons[$Name]
    $iconBorder = $Global:StageIconBorders[$Name]

    switch ($Status) {
        'active' {
            $border.Background = Convert-Brush $Global:Palette.ActiveBg
            $border.BorderBrush = Convert-Brush $Global:Palette.ActiveBorder
            $text.Foreground = Convert-Brush $Global:Palette.ActiveText
            $iconBorder.Background = Convert-Brush $Global:Palette.ActiveIconBg
            $icon.Foreground = Convert-Brush $Global:Palette.ActiveIconFg
        }
        'done' {
            $border.Background = Convert-Brush $Global:Palette.DoneBg
            $border.BorderBrush = Convert-Brush $Global:Palette.DoneBorder
            $text.Foreground = Convert-Brush $Global:Palette.DoneText
            $iconBorder.Background = Convert-Brush $Global:Palette.DoneIconBg
            $icon.Foreground = Convert-Brush $Global:Palette.DoneIconFg
        }
        default {
            $border.Background = Convert-Brush $Global:Palette.PendingBg
            if ($Global:SelectedStage -eq $Name) {
                $border.BorderBrush = Convert-Brush '#2F8CFF'
            } else {
                $border.BorderBrush = Convert-Brush $Global:Palette.PendingBorder
            }
            $text.Foreground = Convert-Brush $Global:Palette.PendingText
            $iconBorder.Background = Convert-Brush $Global:Palette.PendingIconBg
            $icon.Foreground = Convert-Brush $Global:Palette.PendingIconFg
        }
    }
}

function Reset-AllStagesVisual {
    foreach ($key in $Global:StageBorders.Keys) { Set-StageVisual $key 'pending' }
}

$Global:OptionEnabled = @{}

function Get-StepKey($Stage, $Text) {
    return "$Stage|$Text"
}

function Get-StepInfo($Text) {
    $map = @{
        'Power Plan -> High Performance' = 'Switches Windows power mode to High Performance. Helps avoid aggressive power saving, but can use more power.'
        'Win32PrioritySeparation -> 0x2E' = 'Writes HKLM PriorityControl\Win32PrioritySeparation to favor foreground responsiveness.'
        'CPU Core Parking -> Disabled' = 'Sets AC processor core parking minimum cores to 100 percent for the current power scheme.'
        'Game DVR / Game Bar -> Disabled' = 'Disables GameDVR_Enabled under HKCU GameConfigStore to reduce capture/background overhead.'
        'Visual Effects -> Best Performance' = 'Sets Explorer VisualFXSetting to performance mode. Some animations and effects may be reduced.'
        'Mouse/Keyboard Input Queue -> Reduced' = 'Adjusts mouclass/kbdclass queue sizes. Reboot is recommended for driver-level values.'
        'GPU Hardware Scheduling -> Enabled' = 'Sets GraphicsDrivers HwSchMode to 2. Requires compatible GPU/driver and a reboot.'
        'MMCSS Responsiveness / Network Throttling' = 'Sets SystemResponsiveness to 0 and NetworkThrottlingIndex to 0xFFFFFFFF in Multimedia SystemProfile.'
        'Nagle Algorithm -> Disabled' = 'Adds TcpAckFrequency and TCPNoDelay to the active adapter interface registry path.'
        'DNS -> Cloudflare' = 'Changes the active adapter IPv4 DNS servers to 1.1.1.1 and 1.0.0.1.'
        'Network Adapter Advanced Properties' = 'Attempts to disable power-saving/offload features and enable RSS on the active physical adapter.'
        'Reset Winsock / TCP-IP Stack / DNS Cache' = 'Runs ipconfig flushdns plus netsh winsock and TCP/IP reset. Reboot recommended.'
        'Network Throttling -> Absolute Max' = 'Writes NetworkThrottlingIndex to 0xFFFFFFFF using the registry helper.'
        'BCD Timer Tweaks' = 'Changes current boot timer settings with bcdedit. Advanced setting; reboot required.'
        'TCP Global Stack Overhaul' = 'Runs netsh TCP global commands such as RSS, RSC, ECN, Fast Open, and congestion provider.'
        'Keyboard Queue Size -> 10' = 'Sets kbdclass KeyboardDataQueueSize to 10 for a lower queue target. Reboot recommended.'
        'Ndu Driver -> Disabled' = 'Sets the Ndu service Start value to Disabled. Can reduce tracking overhead but may affect network usage reporting.'
        'Disable optional services' = 'Stops and disables services from the optional list, saving original startup types for this session.'
        'Wipe caches' = 'Clears temp, shader, browser, FiveM, and GTA cache paths. It asks before wiping the Recycle Bin.'
        'Optimize storage' = 'Requests Optimize-Volume on fixed drives. SSDs normally receive TRIM.'
        'Windows UX/Privacy Tweaks' = 'Applies UI speed, suggestions, advertising, clipboard, feed, autorun, and timeout registry tweaks.'
        'Disable Hibernation / Delivery Optimization' = 'Turns hibernation off, sets Delivery Optimization to Manual, and disables memory compression.'
    }

    if ($map.ContainsKey($Text)) { return $map[$Text] }
    return 'This option runs the matching function in the script. Review the log after running for exact results.'
}

function Get-StageByName($Name) {
    $stages = Get-TuningStages
    return $stages | Where-Object { $_.Name -eq $Name } | Select-Object -First 1
}

function New-OptionCard($StageName, $Step) {
    $key = Get-StepKey $StageName $Step.Text
    if (-not $Global:OptionEnabled.ContainsKey($key)) { $Global:OptionEnabled[$key] = $true }

    $card = New-Object System.Windows.Controls.Border
    $card.CornerRadius = 8
    $card.Padding = '12,10'
    $card.Margin = '0,0,0,8'
    $card.Background = Convert-Brush '#0F131A'
    $card.BorderBrush = Convert-Brush '#1F2530'
    $card.BorderThickness = 1

    $grid = New-Object System.Windows.Controls.Grid
    $colText = New-Object System.Windows.Controls.ColumnDefinition
    $colText.Width = New-Object System.Windows.GridLength(1, [System.Windows.GridUnitType]::Star)
    $colSwitch = New-Object System.Windows.Controls.ColumnDefinition
    $colSwitch.Width = New-Object System.Windows.GridLength(50)
    [void]$grid.ColumnDefinitions.Add($colText)
    [void]$grid.ColumnDefinitions.Add($colSwitch)

    $textStack = New-Object System.Windows.Controls.StackPanel
    [System.Windows.Controls.Grid]::SetColumn($textStack, 0)

    $title = New-Object System.Windows.Controls.TextBlock
    $title.Text = $Step.Text
    $title.Foreground = Convert-Brush '#F1F1F1'
    $title.FontFamily = 'Segoe UI'
    $title.FontSize = 12.5
    $title.FontWeight = 'Bold'
    $title.TextWrapping = 'Wrap'
    $title.Margin = '0,0,10,4'

    $info = New-Object System.Windows.Controls.TextBlock
    $info.Text = Get-StepInfo $Step.Text
    $info.TextWrapping = 'Wrap'
    $info.Foreground = Convert-Brush '#7C8494'
    $info.FontFamily = 'Segoe UI'
    $info.FontSize = 11
    $info.Margin = '0,0,10,0'

    [void]$textStack.Children.Add($title)
    [void]$textStack.Children.Add($info)

    $check = New-Object System.Windows.Controls.CheckBox
    $check.IsChecked = [bool]$Global:OptionEnabled[$key]
    $check.Tag = $key
    $check.VerticalAlignment = 'Top'
    $check.HorizontalAlignment = 'Right'
    $check.Margin = '0,2,0,0'
    $check.Style = $Global:ToggleSwitchStyle
    $check.Add_Checked({ $Global:OptionEnabled[$this.Tag] = $true })
    $check.Add_Unchecked({ $Global:OptionEnabled[$this.Tag] = $false })
    [System.Windows.Controls.Grid]::SetColumn($check, 1)

    [void]$grid.Children.Add($textStack)
    [void]$grid.Children.Add($check)
    $card.Child = $grid
    return $card
}

function Select-Stage($Name) {
    if ($Global:IsRunning) { return }
    $Global:SelectedStage = $Name
    Reset-AllStagesVisual

    $TxtStageTitle.Text = $Name
    $TxtStageSummary.Text = if ($Global:StageSummary.ContainsKey($Name)) { $Global:StageSummary[$Name] } else { 'No summary available.' }
    $OptionsPanel.Children.Clear()

    $stage = Get-StageByName $Name
    if (-not $stage) { return }

    foreach ($step in $stage.Steps) {
        [void]$OptionsPanel.Children.Add((New-OptionCard $Name $step))
    }
}

function Set-SelectedStageOptions($Enabled) {
    $stage = Get-StageByName $Global:SelectedStage
    if (-not $stage) { return }

    foreach ($step in $stage.Steps) {
        $Global:OptionEnabled[(Get-StepKey $stage.Name $step.Text)] = [bool]$Enabled
    }
    Select-Stage $Global:SelectedStage
}

function Get-SelectedTuningStages {
    $selected = @()
    foreach ($stage in (Get-TuningStages)) {
        $steps = @()
        foreach ($step in $stage.Steps) {
            $key = Get-StepKey $stage.Name $step.Text
            if (-not $Global:OptionEnabled.ContainsKey($key)) { $Global:OptionEnabled[$key] = $true }
            if ([bool]$Global:OptionEnabled[$key]) { $steps += $step }
        }

        if ($steps.Count -gt 0) {
            $selected += @{ Name = $stage.Name; Steps = $steps }
        }
    }
    return $selected
}

function Set-AllOptions($Enabled) {
    foreach ($stage in (Get-TuningStages)) {
        foreach ($step in $stage.Steps) {
            $Global:OptionEnabled[(Get-StepKey $stage.Name $step.Text)] = [bool]$Enabled
        }
    }
    if ($Global:SelectedStage) { Select-Stage $Global:SelectedStage }
    if ($Enabled) {
        Add-Log 'All tweaks enabled' 'success'
    } else {
        Add-Log 'All tweaks disabled' 'warn'
    }
}

$BtnDisableAll.Add_Click({
    if ($Global:IsRunning) { return }
    Set-AllOptions $false
})

function Refresh-UI {
    $frame = New-Object System.Windows.Threading.DispatcherFrame
    $callback = [System.Windows.Threading.DispatcherOperationCallback]{
        param($f)
        $f.Continue = $false
        return $null
    }
    [void]$window.Dispatcher.BeginInvoke([System.Windows.Threading.DispatcherPriority]::Background, $callback, $frame)
    [System.Windows.Threading.Dispatcher]::PushFrame($frame)
}

function Add-Log($Text, $Kind = 'info') {
    $ts = Get-Date -Format 'HH:mm:ss'
    $color = switch ($Kind) {
        'success' { '#3ddc84' }
        'warn'    { '#E6A339' }
        'title'   { '#4FA0FF' }
        default   { '#c8c8ce' }
    }

    $tb = New-Object System.Windows.Controls.TextBlock
    $tb.TextWrapping = 'Wrap'
    $run1 = New-Object System.Windows.Documents.Run("[$ts] ")
    $run1.Foreground = Convert-Brush '#4A4F5C'
    $run2 = New-Object System.Windows.Documents.Run($Text)
    $run2.Foreground = Convert-Brush $color
    if ($Kind -eq 'title') { $run2.FontWeight = 'Bold' }
    [void]$tb.Inlines.Add($run1)
    [void]$tb.Inlines.Add($run2)
    [void]$ListLog.Items.Add($tb)
    $ListLog.ScrollIntoView($tb)
}

$Global:PulseAnim = New-Object System.Windows.Media.Animation.DoubleAnimation
$Global:PulseAnim.From = 1.0
$Global:PulseAnim.To = 0.25
$Global:PulseAnim.Duration = New-Object System.Windows.Duration([TimeSpan]::FromSeconds(0.6))
$Global:PulseAnim.AutoReverse = $true
$Global:PulseAnim.RepeatBehavior = [System.Windows.Media.Animation.RepeatBehavior]::Forever

function Set-Status($Text, $Color) {
    $StatusText.Text = $Text
    $StatusDot.Foreground = Convert-Brush $Color
    if ($Text -eq 'RUNNING') {
        $StatusDot.BeginAnimation([System.Windows.Controls.TextBlock]::OpacityProperty, $Global:PulseAnim)
    } else {
        $StatusDot.BeginAnimation([System.Windows.Controls.TextBlock]::OpacityProperty, $null)
        $StatusDot.Opacity = 1
    }
}

function Set-Progress($Current, $Total) {
    if ($Total -le 0) { $Total = 1 }
    $pct = [math]::Round(($Current / $Total) * 100)
    $pct = [math]::Max(0, [math]::Min(100, $pct))
    $ProgressPercent.Text = "$pct%"
    $ProgressFill.Width = 195 * ($pct / 100)
}

function Play-CompletionChime {
    try { [System.Media.SystemSounds]::Asterisk.Play() } catch {}
    try {
        [console]::Beep(1046,110)
        [console]::Beep(1318,110)
        [console]::Beep(1568,160)
    } catch {}
}

function Get-ActiveAdapter {
    try {
        return Get-NetAdapter -Physical -ErrorAction SilentlyContinue |
            Where-Object { $_.Status -eq 'Up' } |
            Sort-Object -Property ifIndex |
            Select-Object -First 1
    } catch {
        return $null
    }
}

function Load-Spec {
    try {
        $os = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop
        $TxtOS.Text = ($os.Caption -replace 'Microsoft ', '')
    } catch { $TxtOS.Text = 'N/A' }

    try {
        $cpu = Get-CimInstance Win32_Processor -ErrorAction Stop | Select-Object -First 1
        $TxtCPU.Text = ($cpu.Name.Trim() -replace '\(R\)', '' -replace '\(TM\)', '')
    } catch { $TxtCPU.Text = 'N/A' }

    try {
        $os2 = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop
        $TxtRAM.Text = "$([math]::Round(($os2.TotalVisibleMemorySize / 1MB), 1)) GB"
    } catch { $TxtRAM.Text = 'N/A' }

    try {
        $adapter = Get-ActiveAdapter
        if ($adapter -and $adapter.LinkSpeed) {
            $TxtNET.Text = "$([math]::Round($adapter.LinkSpeed / 1000000000, 1)) Gbps"
        } else {
            $TxtNET.Text = 'N/A'
        }
    } catch { $TxtNET.Text = 'N/A' }
}

$Global:OptionalServices = @(
    'Fax','RemoteRegistry','WbioSrvc','bthserv',
    'XblAuthManager','XblGameSave','XboxNetApiSvc','XboxGipSvc',
    'Spooler','MapsBroker','RetailDemo','lfsvc','TabletInputService',
    'wisvc','SCardSvr','ScDeviceEnum','WerSvc'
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
    Add-Log "Disabled $count optional services" 'success'
}

function Restore-OptionalServices {
    if (-not $Global:Orig.ServiceStates -or $Global:Orig.ServiceStates.Count -eq 0) {
        Add-Log 'No original service data found for this session' 'warn'
        return
    }

    foreach ($svcName in $Global:Orig.ServiceStates.Keys) {
        try {
            Set-Service -Name $svcName -StartupType $Global:Orig.ServiceStates[$svcName] -ErrorAction SilentlyContinue
            if ($Global:Orig.ServiceStates[$svcName] -eq 'Automatic') {
                Start-Service -Name $svcName -ErrorAction SilentlyContinue
            }
        } catch {}
    }
    Add-Log 'All services restored' 'success'
}

function Clear-AllCaches {
    $confirm = [System.Windows.MessageBox]::Show(
        "Clearing cache can also empty the Recycle Bin.`nProceed with Recycle Bin wipe?",
        'Confirm Cache Wipe',
        [System.Windows.MessageBoxButton]::YesNo,
        [System.Windows.MessageBoxImage]::Warning
    )

    $paths = @(
        "$env:TEMP\*",
        "$env:WINDIR\Temp\*",
        "$env:WINDIR\Prefetch\*",
        "$env:LOCALAPPDATA\D3DSCache\*",
        "$env:LOCALAPPDATA\NVIDIA\DXCache\*",
        "$env:LOCALAPPDATA\NVIDIA\GLCache\*",
        "$env:LOCALAPPDATA\AMD\DxCache\*",
        "$env:LOCALAPPDATA\AMD\DxcCache\*",
        "$env:WINDIR\SoftwareDistribution\Download\*",
        "$env:LOCALAPPDATA\Microsoft\Windows\Explorer\thumbcache_*.db",
        "$env:LOCALAPPDATA\Google\Chrome\User Data\Default\Cache\*",
        "$env:LOCALAPPDATA\Microsoft\Edge\User Data\Default\Cache\*",
        "$env:LOCALAPPDATA\Mozilla\Firefox\Profiles\*\cache2\*",
        "$env:LOCALAPPDATA\FiveM\FiveM.app\cache\*",
        "$env:LOCALAPPDATA\FiveM\FiveM.app\data\cache\*",
        "$env:USERPROFILE\Documents\Rockstar Games\GTA V\cache*"
    )

    foreach ($path in $paths) {
        try { Remove-Item -Path $path -Recurse -Force -ErrorAction SilentlyContinue } catch {}
    }

    if ($confirm -eq [System.Windows.MessageBoxResult]::Yes) {
        try {
            Clear-RecycleBin -Force -ErrorAction SilentlyContinue
            Add-Log 'Cache and Recycle Bin wiped' 'success'
        } catch {
            Add-Log 'Cache wiped; Recycle Bin wipe failed or was unavailable' 'warn'
        }
    } else {
        Add-Log 'Cache wiped; Recycle Bin skipped' 'success'
    }
}

function Set-NetworkAdapterTweaks {
    try {
        $adapter = Get-ActiveAdapter
        if (-not $adapter) { Add-Log 'No active network adapter found' 'warn'; return }

        $advProps = @{
            'Energy Efficient Ethernet' = 'Disabled'
            'Green Ethernet' = 'Disabled'
            'Interrupt Moderation' = 'Disabled'
            'Flow Control' = 'Disabled'
            'Large Send Offload V2 (IPv4)' = 'Disabled'
            'Large Send Offload V2 (IPv6)' = 'Disabled'
            'Jumbo Packet' = 'Disabled'
            'Receive Side Scaling' = 'Enabled'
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
        Add-Log "Tuned adapter properties on $($adapter.Name)" 'success'
    } catch {
        Add-Log 'Some adapter properties are unsupported on this NIC' 'warn'
    }
}

function Restore-NetworkAdapterTweaks {
    if (-not $Global:Orig.NetAdvProps -or -not $Global:Orig.NetAdapterName) {
        Add-Log 'No original adapter data found' 'warn'
        return
    }

    foreach ($key in $Global:Orig.NetAdvProps.Keys) {
        try {
            Set-NetAdapterAdvancedProperty -Name $Global:Orig.NetAdapterName -DisplayName $key -DisplayValue $Global:Orig.NetAdvProps[$key] -ErrorAction SilentlyContinue
        } catch {}
    }
    Add-Log 'Adapter properties restored' 'success'
}

function Invoke-NetworkReset {
    try {
        ipconfig /flushdns | Out-Null
        netsh winsock reset | Out-Null
        netsh int ip reset | Out-Null
        Add-Log 'DNS cache, Winsock, and TCP/IP stack reset; reboot recommended' 'success'
    } catch {
        Add-Log 'Network stack reset failed' 'warn'
    }
}

function Optimize-Storage {
    try {
        $volumes = Get-Volume | Where-Object { $_.DriveType -eq 'Fixed' -and $_.DriveLetter }
        foreach ($vol in $volumes) {
            try {
                Optimize-Volume -DriveLetter $vol.DriveLetter -ReTrim -ErrorAction SilentlyContinue
                Add-Log "Storage optimization requested for drive $($vol.DriveLetter):" 'success'
            } catch {
                Add-Log "Storage optimization failed on drive $($vol.DriveLetter):" 'warn'
            }
        }
    } catch {
        Add-Log 'Storage optimization failed' 'warn'
    }
}

function Set-NetworkThrottlingRegAdd {
    $p = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile'
    Save-RegSnapshot 'AdvancedTweaks' $p 'NetworkThrottlingIndex'
    Set-RegValue $p 'NetworkThrottlingIndex' ([uint32]0xffffffff) 'DWord'
    Add-Log 'NetworkThrottlingIndex set to 0xFFFFFFFF' 'success'
}

function Get-BcdValue($Key) {
    try {
        $out = bcdedit /enum '{current}' 2>$null
        foreach ($line in $out) {
            if ($line -match "^\s*$Key\s+(.+)$") { return $matches[1].Trim() }
        }
    } catch {}
    return $null
}

function Set-BcdTweaks {
    try {
        $Global:Orig.Bcd_useplatformtick = Get-BcdValue 'useplatformtick'
        $Global:Orig.Bcd_disabledynamictick = Get-BcdValue 'disabledynamictick'
        $Global:Orig.Bcd_tscsyncpolicy = Get-BcdValue 'tscsyncpolicy'
        bcdedit /set useplatformtick yes | Out-Null
        bcdedit /set disabledynamictick yes | Out-Null
        bcdedit /set tscsyncpolicy Enhanced | Out-Null
        Add-Log 'BCD timer tweaks applied; reboot required' 'success'
    } catch {
        Add-Log 'BCD timer tweaks failed' 'warn'
    }
}

function Restore-BcdTweaks {
    try {
        if ($Global:Orig.Bcd_useplatformtick) { bcdedit /set useplatformtick $Global:Orig.Bcd_useplatformtick | Out-Null } else { bcdedit /deletevalue useplatformtick 2>$null | Out-Null }
        if ($Global:Orig.Bcd_disabledynamictick) { bcdedit /set disabledynamictick $Global:Orig.Bcd_disabledynamictick | Out-Null } else { bcdedit /deletevalue disabledynamictick 2>$null | Out-Null }
        if ($Global:Orig.Bcd_tscsyncpolicy) { bcdedit /set tscsyncpolicy $Global:Orig.Bcd_tscsyncpolicy | Out-Null } else { bcdedit /deletevalue tscsyncpolicy 2>$null | Out-Null }
        Add-Log 'BCD timer tweaks restored; reboot required' 'success'
    } catch {
        Add-Log 'BCD restore failed' 'warn'
    }
}

function Invoke-NetshList($Commands, $DoneText) {
    $ok = 0
    $fail = 0
    foreach ($cmd in $Commands) {
        try {
            $p = Start-Process -FilePath netsh.exe -ArgumentList $cmd -WindowStyle Hidden -Wait -PassThru
            if ($p.ExitCode -eq 0) { $ok++ } else { $fail++ }
        } catch {
            $fail++
        }
    }
    Add-Log "$DoneText ($ok applied, $fail skipped/unsupported)" 'success'
}

function Set-TcpGlobalTweaks {
    Invoke-NetshList @(
        'int tcp set global autotuninglevel=disabled',
        'int tcp set global ecncapability=disabled',
        'int tcp set global timestamps=disabled',
        'int tcp set global rss=enabled',
        'int tcp set global rsc=disabled',
        'int tcp set global fastopen=enabled',
        'int tcp set heuristics disabled',
        'int tcp set global autotuninglevel=normal',
        'int tcp set global chimney=disabled',
        'int tcp set global nonsackrttresiliency=disabled',
        'int tcp set global maxsynretransmissions=3',
        'int tcp set supplemental template=internet congestionprovider=ctcp'
    ) 'TCP global stack tuned'
}

function Restore-TcpGlobalTweaks {
    Invoke-NetshList @(
        'int tcp set global autotuninglevel=normal',
        'int tcp set global ecncapability=default',
        'int tcp set global timestamps=default',
        'int tcp set global rss=enabled',
        'int tcp set global rsc=enabled',
        'int tcp set global fastopen=default',
        'int tcp set heuristics default',
        'int tcp set global chimney=automatic',
        'int tcp set global nonsackrttresiliency=disabled',
        'int tcp set global maxsynretransmissions=2',
        'int tcp set supplemental template=internet congestionprovider=default'
    ) 'TCP global stack reverted'
}

function Set-WindowsUxTweaks {
    $tweaks = @(
        @{ Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='TaskbarAnimations'; Value=0; Kind='DWord' },
        @{ Path='HKCU:\Control Panel\Desktop'; Name='UserPreferencesMask'; Value=([byte[]](0x90,0x12,0x03,0x80,0x10,0x00,0x00,0x00)); Kind='Binary' },
        @{ Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='ListviewAlphaSelect'; Value=0; Kind='DWord' },
        @{ Path='HKCU:\Control Panel\Desktop'; Name='MenuShowDelay'; Value='0'; Kind='String' },
        @{ Path='HKCU:\Control Panel\Mouse'; Name='MouseHoverTime'; Value='0'; Kind='String' },
        @{ Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='EnableTransparency'; Value=0; Kind='DWord' },
        @{ Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name='SystemPaneSuggestionsEnabled'; Value=0; Kind='DWord' },
        @{ Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name='SubscribedContent-338388Enabled'; Value=0; Kind='DWord' },
        @{ Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Search'; Name='SearchboxTaskbarMode'; Value=1; Kind='DWord' },
        @{ Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='Start_TrackDocs'; Value=0; Kind='DWord' },
        @{ Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\PushNotifications'; Name='NoTileApplicationNotification'; Value=1; Kind='DWord' },
        @{ Path='HKCU:\Software\Microsoft\Clipboard'; Name='EnableClipboardHistory'; Value=0; Kind='DWord' },
        @{ Path='HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Privacy'; Name='TailoredExperiencesWithDiagnosticDataEnabled'; Value=0; Kind='DWord' },
        @{ Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo'; Name='Enabled'; Value=0; Kind='DWord' },
        @{ Path='HKCU:\Software\Microsoft\Siuf\Rules'; Name='NumberOfSIUFInPeriod'; Value=0; Kind='DWord' },
        @{ Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='HideSCAMeetNow'; Value=1; Kind='DWord' },
        @{ Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Feeds'; Name='ShellFeedsTaskbarViewMode'; Value=2; Kind='DWord' },
        @{ Path='HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent'; Name='DisableWindowsConsumerFeatures'; Value=1; Kind='DWord' },
        @{ Path='HKCU:\Control Panel\Sound'; Name='Beep'; Value='no'; Kind='String' },
        @{ Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer'; Name='NoDriveTypeAutoRun'; Value=255; Kind='DWord' },
        @{ Path='HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management'; Name='ClearPageFileAtShutdown'; Value=0; Kind='DWord' },
        @{ Path='HKLM:\SYSTEM\CurrentControlSet\Control'; Name='WaitToKillServiceTimeout'; Value='2000'; Kind='String' },
        @{ Path='HKCU:\Control Panel\Desktop'; Name='HungAppTimeout'; Value='1000'; Kind='String' },
        @{ Path='HKCU:\Control Panel\Desktop'; Name='AutoEndTasks'; Value='1'; Kind='String' }
    )

    foreach ($t in $tweaks) {
        try {
            Save-RegSnapshot 'UxTweaks' $t.Path $t.Name
            Set-RegValue $t.Path $t.Name $t.Value $t.Kind
        } catch {}
    }
    Add-Log 'Windows UX and privacy tweaks applied' 'success'
}

function Restore-WindowsUxTweaks {
    if (Restore-RegBucket 'UxTweaks' $null) {
        Add-Log 'UX and privacy tweaks restored' 'success'
    } else {
        Add-Log 'No original UX data found' 'warn'
    }
}

function Disable-MiscFeatures {
    try {
        Get-ScheduledTask -TaskName 'XblGameSaveTask' -ErrorAction SilentlyContinue | Disable-ScheduledTask -ErrorAction SilentlyContinue | Out-Null
        $svc = Get-Service -Name 'DoSvc' -ErrorAction SilentlyContinue
        if ($svc) { $Global:Orig.DoSvcStartType = $svc.StartType }
        Get-Service -Name 'DoSvc' -ErrorAction SilentlyContinue | Set-Service -StartupType Manual -ErrorAction SilentlyContinue
        powercfg /hibernate off 2>$null
        Disable-MMAgent -MemoryCompression -ErrorAction SilentlyContinue | Out-Null
        Add-Log 'Hibernation disabled and Delivery Optimization set to Manual' 'success'
    } catch {
        Add-Log 'Some misc tweaks failed' 'warn'
    }
}

function Restore-MiscFeatures {
    try {
        powercfg /hibernate on 2>$null
        $startType = if ($Global:Orig.DoSvcStartType) { $Global:Orig.DoSvcStartType } else { 'Automatic' }
        Get-Service -Name 'DoSvc' -ErrorAction SilentlyContinue | Set-Service -StartupType $startType -ErrorAction SilentlyContinue
        Get-ScheduledTask -TaskName 'XblGameSaveTask' -ErrorAction SilentlyContinue | Enable-ScheduledTask -ErrorAction SilentlyContinue | Out-Null
        Enable-MMAgent -MemoryCompression -ErrorAction SilentlyContinue | Out-Null
        Add-Log 'Misc features restored' 'success'
    } catch {}
}

function Set-KeyboardQueueAdvanced {
    $p = 'HKLM:\SYSTEM\CurrentControlSet\Services\kbdclass\Parameters'
    Save-RegSnapshot 'AdvancedTweaks' $p 'KeyboardDataQueueSize'
    Set-RegValue $p 'KeyboardDataQueueSize' 10 'DWord'
    Add-Log 'Keyboard Data Queue Size set to 10' 'success'
}

function Set-NduServiceDisable {
    $p = 'HKLM:\SYSTEM\CurrentControlSet\Services\Ndu'
    Save-RegSnapshot 'AdvancedTweaks' $p 'Start'
    Set-RegValue $p 'Start' 4 'DWord'
    Add-Log 'Ndu driver disabled' 'success'
}

function Restore-AdvancedTweaks {
    [void](Restore-RegBucket 'AdvancedTweaks' $null)
    Add-Log 'Advanced registry tweaks restored where session data exists' 'success'
}

function Get-TuningStages {
    return @(
        @{ Name='POWER & PRIORITY'; Steps=@(
            @{ Text='Power Plan -> High Performance'; Action={
                try {
                    $schemeOutput = powercfg /GETACTIVESCHEME
                    if ($schemeOutput -match '([0-9a-fA-F\-]{36})') { $Global:Orig.PowerPlanGuid = $matches[1] }
                } catch {}
                powercfg /SETACTIVE SCHEME_MIN | Out-Null
                Add-Log 'Power Plan set to High Performance' 'success'
            }},
            @{ Text='Win32PrioritySeparation -> 0x2E'; Action={
                $p = 'HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl'
                Save-RegSnapshot 'PowerPriority' $p 'Win32PrioritySeparation'
                Set-RegValue $p 'Win32PrioritySeparation' 0x2E 'DWord'
                Add-Log 'Win32PrioritySeparation set to 0x2E' 'success'
            }},
            @{ Text='CPU Core Parking -> Disabled'; Action={
                powercfg -setacvalueindex scheme_current sub_processor CPMINCORES 100 | Out-Null
                powercfg -setactive scheme_current | Out-Null
                Add-Log 'CPU Core Parking disabled' 'success'
            }}
        )},
        @{ Name='GAME MODE'; Steps=@(
            @{ Text='Game DVR / Game Bar -> Disabled'; Action={
                $p = 'HKCU:\System\GameConfigStore'
                Save-RegSnapshot 'GameMode' $p 'GameDVR_Enabled'
                Set-RegValue $p 'GameDVR_Enabled' 0 'DWord'
                Add-Log 'Game DVR disabled' 'success'
            }},
            @{ Text='Visual Effects -> Best Performance'; Action={
                $p = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects'
                Save-RegSnapshot 'GameMode' $p 'VisualFXSetting'
                Set-RegValue $p 'VisualFXSetting' 2 'DWord'
                Add-Log 'Visual Effects set to Best Performance' 'success'
            }},
            @{ Text='Mouse/Keyboard Input Queue -> Reduced'; Action={
                $mp = 'HKLM:\SYSTEM\CurrentControlSet\Services\mouclass\Parameters'
                $kp = 'HKLM:\SYSTEM\CurrentControlSet\Services\kbdclass\Parameters'
                Save-RegSnapshot 'GameMode' $mp 'MouseDataQueueSize'
                Save-RegSnapshot 'GameMode' $kp 'KeyboardDataQueueSize'
                Set-RegValue $mp 'MouseDataQueueSize' 20 'DWord'
                Set-RegValue $kp 'KeyboardDataQueueSize' 20 'DWord'
                Add-Log 'Mouse and keyboard queue size reduced' 'success'
            }},
            @{ Text='GPU Hardware Scheduling -> Enabled'; Action={
                $p = 'HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers'
                Save-RegSnapshot 'GameMode' $p 'HwSchMode'
                Set-RegValue $p 'HwSchMode' 2 'DWord'
                Add-Log 'GPU Hardware Scheduling enabled; reboot required' 'success'
            }}
        )},
        @{ Name='NETWORK TUNING'; Steps=@(
            @{ Text='MMCSS Responsiveness / Network Throttling'; Action={
                $p = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile'
                Save-RegSnapshot 'NetworkTuning' $p 'SystemResponsiveness'
                Save-RegSnapshot 'NetworkTuning' $p 'NetworkThrottlingIndex'
                Set-RegValue $p 'SystemResponsiveness' 0 'DWord'
                Set-RegValue $p 'NetworkThrottlingIndex' ([uint32]0xffffffff) 'DWord'
                Add-Log 'MMCSS network tuning applied' 'success'
            }},
            @{ Text='Nagle Algorithm -> Disabled'; Action={
                $adapter = Get-ActiveAdapter
                if (-not $adapter) { Add-Log 'No active adapter found; skipping Nagle tweak' 'warn'; return }
                $guid = $adapter.InterfaceGuid.Trim('{','}')
                $ifPath = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\$guid"
                if (Test-Path $ifPath) {
                    $Global:Orig.NagleInterfaceGuid = $guid
                    Save-RegSnapshot 'NetworkTuning' $ifPath 'TcpAckFrequency'
                    Save-RegSnapshot 'NetworkTuning' $ifPath 'TCPNoDelay'
                    Set-RegValue $ifPath 'TcpAckFrequency' 1 'DWord'
                    Set-RegValue $ifPath 'TCPNoDelay' 1 'DWord'
                    Add-Log "Nagle disabled on $($adapter.Name)" 'success'
                } else {
                    Add-Log 'No registry path found for adapter; skipping Nagle tweak' 'warn'
                }
            }},
            @{ Text='DNS -> Cloudflare'; Action={
                $adapter = Get-ActiveAdapter
                if ($adapter) {
                    $Global:Orig.DNSIndex = $adapter.ifIndex
                    $Global:Orig.DNS = (Get-DnsClientServerAddress -InterfaceIndex $adapter.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue).ServerAddresses
                    Set-DnsClientServerAddress -InterfaceIndex $adapter.ifIndex -ServerAddresses '1.1.1.1','1.0.0.1'
                    Add-Log 'DNS set to Cloudflare 1.1.1.1 / 1.0.0.1' 'success'
                } else {
                    Add-Log 'No active adapter found; skipping DNS override' 'warn'
                }
            }},
            @{ Text='Network Adapter Advanced Properties'; Action={ Set-NetworkAdapterTweaks }},
            @{ Text='Reset Winsock / TCP-IP Stack / DNS Cache'; Action={ Invoke-NetworkReset }}
        )},
        @{ Name='ADVANCED TWEAKS'; Steps=@(
            @{ Text='Network Throttling -> Absolute Max'; Action={ Set-NetworkThrottlingRegAdd }},
            @{ Text='BCD Timer Tweaks'; Action={ Set-BcdTweaks }},
            @{ Text='TCP Global Stack Overhaul'; Action={ Set-TcpGlobalTweaks }},
            @{ Text='Keyboard Queue Size -> 10'; Action={ Set-KeyboardQueueAdvanced }},
            @{ Text='Ndu Driver -> Disabled'; Action={ Set-NduServiceDisable }}
        )},
        @{ Name='SERVICES'; Steps=@(
            @{ Text='Disable optional services'; Action={ Disable-OptionalServices }}
        )},
        @{ Name='SYSTEM CLEANUP'; Steps=@(
            @{ Text='Wipe caches'; Action={ Clear-AllCaches }},
            @{ Text='Optimize storage'; Action={ Optimize-Storage }}
        )},
        @{ Name='WINDOWS UX'; Steps=@(
            @{ Text='Windows UX/Privacy Tweaks'; Action={ Set-WindowsUxTweaks }},
            @{ Text='Disable Hibernation / Delivery Optimization'; Action={ Disable-MiscFeatures }}
        )}
    )
}

function Get-ResetStages {
    return @(
        @{ Name='POWER & PRIORITY'; Steps=@(
            @{ Text='Restore original Power Plan'; Action={
                if ($Global:Orig.PowerPlanGuid) {
                    powercfg /SETACTIVE $Global:Orig.PowerPlanGuid | Out-Null
                    Add-Log 'Original Power Plan restored' 'success'
                } else {
                    powercfg /SETACTIVE SCHEME_BALANCED | Out-Null
                    Add-Log 'Original Power Plan not found; defaulted to Balanced' 'warn'
                }
            }},
            @{ Text='Restore Priority / Core Parking'; Action={
                [void](Restore-RegBucket 'PowerPriority' $null)
                powercfg -setacvalueindex scheme_current sub_processor CPMINCORES 5 | Out-Null
                powercfg -setactive scheme_current | Out-Null
                Add-Log 'Priority and core parking restored where possible' 'success'
            }}
        )},
        @{ Name='GAME MODE'; Steps=@(
            @{ Text='Restore Game Mode registry tweaks'; Action={
                if (Restore-RegBucket 'GameMode' $null) { Add-Log 'Game Mode tweaks restored' 'success' } else { Add-Log 'No Game Mode restore data found' 'warn' }
            }}
        )},
        @{ Name='NETWORK TUNING'; Steps=@(
            @{ Text='Restore network registry tweaks'; Action={
                if (Restore-RegBucket 'NetworkTuning' $null) { Add-Log 'Network registry tweaks restored' 'success' } else { Add-Log 'No network restore data found' 'warn' }
            }},
            @{ Text='Restore DNS -> Automatic'; Action={
                if ($Global:Orig.DNSIndex) {
                    Set-DnsClientServerAddress -InterfaceIndex $Global:Orig.DNSIndex -ResetServerAddresses -ErrorAction SilentlyContinue
                    Add-Log 'DNS reverted to automatic' 'success'
                } else {
                    Add-Log 'No original DNS data found' 'warn'
                }
            }},
            @{ Text='Restore Network Adapter Properties'; Action={ Restore-NetworkAdapterTweaks }}
        )},
        @{ Name='ADVANCED TWEAKS'; Steps=@(
            @{ Text='Restore advanced registry tweaks'; Action={ Restore-AdvancedTweaks }},
            @{ Text='Restore BCD Timer Settings'; Action={ Restore-BcdTweaks }},
            @{ Text='Restore TCP Global Stack'; Action={ Restore-TcpGlobalTweaks }}
        )},
        @{ Name='SERVICES'; Steps=@(
            @{ Text='Restore disabled services'; Action={ Restore-OptionalServices }}
        )},
        @{ Name='WINDOWS UX'; Steps=@(
            @{ Text='Restore Windows UX/Privacy'; Action={ Restore-WindowsUxTweaks }},
            @{ Text='Restore Hibernation / Delivery Optimization'; Action={ Restore-MiscFeatures }}
        )}
    )
}

function Invoke-StageRun($Stages, $DoneTitle) {
    $Global:IsRunning = $true
    $BtnRun.IsEnabled = $false
    $BtnRestore.IsEnabled = $false
    $BtnClear.IsEnabled = $false
    Reset-AllStagesVisual
    Set-Status 'RUNNING' '#FFFFFF'

    try {
        $allSteps = @()
        foreach ($stage in $Stages) {
            foreach ($step in $stage.Steps) {
                $allSteps += @{ Stage = $stage.Name; Text = $step.Text; Action = $step.Action }
            }
        }

        $total = $allSteps.Count
        if ($total -eq 0) {
            Add-Log 'No tweaks selected - nothing to run' 'warn'
            return
        }

        $idx = 0
        $currentStage = ''

        foreach ($step in $allSteps) {
            if ($step.Stage -ne $currentStage) {
                if ($currentStage -ne '') { Set-StageVisual $currentStage 'done' }
                $currentStage = $step.Stage
                Set-StageVisual $currentStage 'active'
                Add-Log "-- $currentStage --" 'title'
            }

            $TxtCurrentTask.Text = $step.Text
            Refresh-UI
            try {
                & $step.Action
            } catch {
                Add-Log "Failed: $($step.Text) - $($_.Exception.Message)" 'warn'
            }

            $idx++
            Set-Progress $idx $total
            Refresh-UI
        }

        if ($currentStage -ne '') { Set-StageVisual $currentStage 'done' }
        $TxtCurrentTask.Text = "$DoneTitle - reboot recommended"
        Add-Log "$DoneTitle 100%" 'title'
        Play-CompletionChime
    } catch {
        Add-Log "Run stopped unexpectedly: $($_.Exception.Message)" 'warn'
        $TxtCurrentTask.Text = 'Stopped due to an error - see log'
    } finally {
        # Always restore the UI, even if something above threw an unhandled error,
        # so the app never gets stuck showing RUNNING with disabled buttons.
        Set-Status 'READY' '#3ddc84'
        $Global:IsRunning = $false
        $BtnRun.IsEnabled = $true
        $BtnRestore.IsEnabled = $true
        $BtnClear.IsEnabled = $true
    }
}

$BtnRun.Add_Click({
    if ($Global:IsRunning) { return }
    $selected = Get-SelectedTuningStages
    $totalSelected = 0
    foreach ($s in $selected) { $totalSelected += $s.Steps.Count }
    if ($totalSelected -eq 0) {
        [System.Windows.MessageBox]::Show(
            'No tweaks are ticked. Select at least one option before running.',
            'Nothing selected',
            [System.Windows.MessageBoxButton]::OK,
            [System.Windows.MessageBoxImage]::Information
        ) | Out-Null
        return
    }
    Invoke-StageRun $selected 'SETTING SOFT complete'
})

$BtnRestore.Add_Click({
    if ($Global:IsRunning) { return }
    $confirm = [System.Windows.MessageBox]::Show(
        'Roll the system back to its pre-SETTING SOFT state for this session?',
        'Confirm Restore',
        [System.Windows.MessageBoxButton]::YesNo,
        [System.Windows.MessageBoxImage]::Question
    )
    if ($confirm -eq [System.Windows.MessageBoxResult]::Yes) {
        Invoke-StageRun (Get-ResetStages) 'Restore complete'
    }
})

$BtnClear.Add_Click({
    if ($Global:IsRunning) { return }
    $ListLog.Items.Clear()
    $TxtCurrentTask.Text = 'Waiting to start...'
    Set-Progress 0 1
    Reset-AllStagesVisual
    Add-Log 'Log cleared'
})

Load-Spec

$timer = New-Object System.Windows.Threading.DispatcherTimer
$timer.Interval = [TimeSpan]::FromSeconds(2)
$timer.Add_Tick({
    try {
        if (-not $Global:IsRunning) {
            $p = Test-Connection -ComputerName 8.8.8.8 -Count 1 -ErrorAction SilentlyContinue
            if ($p) { $TxtNET.Text = "$([math]::Round($p.ResponseTime,0)) ms" } else { $TxtNET.Text = 'N/A' }
        }
    } catch {}
})
$timer.Start()

Add-Log 'SETTING SOFT initialized' 'title'
Add-Log "OS: $($TxtOS.Text)"
Add-Log "CPU: $($TxtCPU.Text)"
Add-Log "RAM: $($TxtRAM.Text)"
if (-not $Global:IsAdmin) { Add-Log 'Not running as Administrator; some tweaks will be skipped' 'warn' }
Add-Log 'Hit RUN SETTING SOFT to start the tuning sequence'
Add-Log 'Hit RESTORE ORIGINAL to roll back values captured during this session'

$window.Add_Closed({ $timer.Stop() })
[void]$window.ShowDialog()
