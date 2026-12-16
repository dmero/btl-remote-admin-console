#Requires -Version 5.1
<#
.SYNOPSIS
    BTL Remote Administration Console - DameWare-style remote support tool
.DESCRIPTION
    Enterprise remote desktop and administration tool for BTL domain.
    Supports -sa account authentication, RDP, shadowing, PSRemoting,
    and standard MMC remote tools.
.NOTES
    Author  : IT Administration - BTL Domain
    Requires: PowerShell 5.1+, RSAT Tools, WinRM configured on targets
#>

Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName Microsoft.VisualBasic

# ─────────────────────────────────────────────
#  XAML LAYOUT
# ─────────────────────────────────────────────
[xml]$XAML = @'
<Window
    xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
    Title="BTL Remote Administration Console"
    Height="750" Width="980"
    MinHeight="650" MinWidth="850"
    WindowStartupLocation="CenterScreen"
    Background="#0D0F14"
    FontFamily="Consolas">

  <Window.Resources>

    <!-- Color Palette -->
    <SolidColorBrush x:Key="BgDeep"        Color="#0D0F14"/>
    <SolidColorBrush x:Key="BgPanel"       Color="#12151C"/>
    <SolidColorBrush x:Key="BgCard"        Color="#181C26"/>
    <SolidColorBrush x:Key="BgHover"       Color="#1E2333"/>
    <SolidColorBrush x:Key="AccentBlue"    Color="#1A8FFF"/>
    <SolidColorBrush x:Key="AccentCyan"    Color="#00D4FF"/>
    <SolidColorBrush x:Key="AccentGreen"   Color="#00E676"/>
    <SolidColorBrush x:Key="AccentAmber"   Color="#FFB300"/>
    <SolidColorBrush x:Key="AccentRed"     Color="#FF3D57"/>
    <SolidColorBrush x:Key="TextPrimary"   Color="#E8EAF0"/>
    <SolidColorBrush x:Key="TextSecondary" Color="#7A8299"/>
    <SolidColorBrush x:Key="TextMuted"     Color="#3D4560"/>
    <SolidColorBrush x:Key="BorderSubtle"  Color="#1E2333"/>
    <SolidColorBrush x:Key="BorderActive"  Color="#1A8FFF"/>

    <!-- Button Style -->
    <Style x:Key="ActionBtn" TargetType="Button">
      <Setter Property="Background"   Value="#1A8FFF"/>
      <Setter Property="Foreground"   Value="#E8EAF0"/>
      <Setter Property="BorderThickness" Value="0"/>
      <Setter Property="Padding"      Value="14,8"/>
      <Setter Property="Cursor"       Value="Hand"/>
      <Setter Property="FontFamily"   Value="Consolas"/>
      <Setter Property="FontSize"     Value="12"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="bd" Background="{TemplateBinding Background}"
                    CornerRadius="4" Padding="{TemplateBinding Padding}">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="bd" Property="Background" Value="#338FFF"/>
              </Trigger>
              <Trigger Property="IsPressed" Value="True">
                <Setter TargetName="bd" Property="Background" Value="#0066CC"/>
              </Trigger>
              <Trigger Property="IsEnabled" Value="False">
                <Setter TargetName="bd" Property="Background" Value="#1E2333"/>
                <Setter Property="Foreground" Value="#3D4560"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <Style x:Key="DangerBtn" TargetType="Button" BasedOn="{StaticResource ActionBtn}">
      <Setter Property="Background" Value="#CC2233"/>
      <Style.Triggers>
        <Trigger Property="IsMouseOver" Value="True">
          <Setter Property="Background" Value="#FF3D57"/>
        </Trigger>
      </Style.Triggers>
    </Style>

    <Style x:Key="GreenBtn" TargetType="Button" BasedOn="{StaticResource ActionBtn}">
      <Setter Property="Background" Value="#007A3D"/>
      <Style.Triggers>
        <Trigger Property="IsMouseOver" Value="True">
          <Setter Property="Background" Value="#00C060"/>
        </Trigger>
      </Style.Triggers>
    </Style>

    <Style x:Key="AmberBtn" TargetType="Button" BasedOn="{StaticResource ActionBtn}">
      <Setter Property="Background" Value="#A07000"/>
      <Style.Triggers>
        <Trigger Property="IsMouseOver" Value="True">
          <Setter Property="Background" Value="#FFB300"/>
        </Trigger>
      </Style.Triggers>
    </Style>

    <!-- TextBox Style -->
    <Style x:Key="InputBox" TargetType="TextBox">
      <Setter Property="Background"       Value="#181C26"/>
      <Setter Property="Foreground"       Value="#E8EAF0"/>
      <Setter Property="CaretBrush"       Value="#1A8FFF"/>
      <Setter Property="BorderBrush"      Value="#1E2333"/>
      <Setter Property="BorderThickness"  Value="1"/>
      <Setter Property="Padding"          Value="10,8"/>
      <Setter Property="FontFamily"       Value="Consolas"/>
      <Setter Property="FontSize"         Value="13"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="TextBox">
            <Border x:Name="bd" Background="{TemplateBinding Background}"
                    BorderBrush="{TemplateBinding BorderBrush}"
                    BorderThickness="{TemplateBinding BorderThickness}"
                    CornerRadius="4">
              <ScrollViewer x:Name="PART_ContentHost" Margin="{TemplateBinding Padding}"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsFocused" Value="True">
                <Setter TargetName="bd" Property="BorderBrush" Value="#1A8FFF"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <!-- PasswordBox Style -->
    <Style x:Key="InputPass" TargetType="PasswordBox">
      <Setter Property="Background"      Value="#181C26"/>
      <Setter Property="Foreground"      Value="#E8EAF0"/>
      <Setter Property="CaretBrush"      Value="#1A8FFF"/>
      <Setter Property="BorderBrush"     Value="#1E2333"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="Padding"         Value="10,8"/>
      <Setter Property="FontFamily"      Value="Consolas"/>
      <Setter Property="FontSize"        Value="13"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="PasswordBox">
            <Border x:Name="bd" Background="{TemplateBinding Background}"
                    BorderBrush="{TemplateBinding BorderBrush}"
                    BorderThickness="{TemplateBinding BorderThickness}"
                    CornerRadius="4">
              <ScrollViewer x:Name="PART_ContentHost" Margin="{TemplateBinding Padding}"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsFocused" Value="True">
                <Setter TargetName="bd" Property="BorderBrush" Value="#1A8FFF"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <!-- Label style -->
    <Style x:Key="FieldLabel" TargetType="TextBlock">
      <Setter Property="Foreground"  Value="#7A8299"/>
      <Setter Property="FontSize"    Value="10"/>
      <Setter Property="FontFamily"  Value="Consolas"/>
      <Setter Property="Margin"      Value="0,0,0,4"/>
    </Style>

    <!-- Section header -->
    <Style x:Key="SectionHead" TargetType="TextBlock">
      <Setter Property="Foreground"  Value="#1A8FFF"/>
      <Setter Property="FontSize"    Value="10"/>
      <Setter Property="FontFamily"  Value="Consolas"/>
      <Setter Property="FontWeight"  Value="Bold"/>
      <Setter Property="Margin"      Value="0,0,0,10"/>
    </Style>

    <!-- Status badge -->
    <Style x:Key="StatusDot" TargetType="Ellipse">
      <Setter Property="Width"  Value="8"/>
      <Setter Property="Height" Value="8"/>
      <Setter Property="Margin" Value="0,0,6,0"/>
      <Setter Property="VerticalAlignment" Value="Center"/>
    </Style>

  </Window.Resources>

  <Grid>
    <Grid.RowDefinitions>
      <RowDefinition Height="52"/>   <!-- Header bar -->
      <RowDefinition Height="*"/>    <!-- Main content -->
      <RowDefinition Height="28"/>   <!-- Status bar -->
    </Grid.RowDefinitions>

    <!-- ══ HEADER ══ -->
    <Border Grid.Row="0" Background="#12151C"
            BorderBrush="#1E2333" BorderThickness="0,0,0,1">
      <Grid Margin="18,0">
        <Grid.ColumnDefinitions>
          <ColumnDefinition Width="Auto"/>
          <ColumnDefinition Width="*"/>
          <ColumnDefinition Width="Auto"/>
        </Grid.ColumnDefinitions>

        <!-- Logo / Title -->
        <StackPanel Grid.Column="0" Orientation="Horizontal" VerticalAlignment="Center">
          <Border Width="28" Height="28" CornerRadius="4"
                  Background="#1A8FFF" Margin="0,0,10,0">
            <TextBlock Text="&#xE756;" FontFamily="Segoe MDL2 Assets"
                       FontSize="14" Foreground="White"
                       HorizontalAlignment="Center" VerticalAlignment="Center"/>
          </Border>
          <StackPanel VerticalAlignment="Center">
            <TextBlock Text="REMOTE ADMIN CONSOLE" Foreground="#E8EAF0"
                       FontSize="13" FontWeight="Bold" FontFamily="Consolas"/>
            <TextBlock Text="BTL Domain  ·  IT Administration" Foreground="#3D4560"
                       FontSize="9" FontFamily="Consolas"/>
          </StackPanel>
        </StackPanel>

        <!-- Running user indicator -->
        <StackPanel Grid.Column="2" Orientation="Horizontal" VerticalAlignment="Center">
          <TextBlock x:Name="lblCurrentUser" Text=""
                     Foreground="#7A8299" FontSize="10" FontFamily="Consolas"
                     VerticalAlignment="Center" Margin="0,0,10,0"/>
          <Ellipse x:Name="dotOnline" Style="{StaticResource StatusDot}" Fill="#00E676"/>
        </StackPanel>
      </Grid>
    </Border>

    <!-- ══ MAIN CONTENT ══ -->
    <Grid Grid.Row="1" Margin="14,12,14,0">
      <Grid.ColumnDefinitions>
        <ColumnDefinition Width="270"/>   <!-- Left panel: connect -->
        <ColumnDefinition Width="10"/>    <!-- Gutter -->
        <ColumnDefinition Width="*"/>     <!-- Right panel: info + actions -->
      </Grid.ColumnDefinitions>

      <!-- ── LEFT PANEL ── -->
      <Border Grid.Column="0" Background="#12151C" CornerRadius="8"
              BorderBrush="#1E2333" BorderThickness="1" Padding="18">
        <StackPanel>

          <!-- Target Computer -->
          <TextBlock Text="TARGET COMPUTER" Style="{StaticResource SectionHead}"/>
          <TextBlock Text="HOSTNAME / IP ADDRESS" Style="{StaticResource FieldLabel}"/>
          <TextBox x:Name="txtComputer" Style="{StaticResource InputBox}"
                   ToolTip="Enter computer name (e.g. BTLPC001) or IP address"/>
          <Separator Margin="0,18,0,18" Background="#1E2333"/>

          <!-- Credentials -->
          <TextBlock Text="AUTHENTICATION" Style="{StaticResource SectionHead}"/>
          <TextBlock Text="DOMAIN\USERNAME (-sa)" Style="{StaticResource FieldLabel}"/>
          <TextBox x:Name="txtUsername" Style="{StaticResource InputBox}"
                   ToolTip="e.g. BTL\jsmith-sa  (leave blank to use current session)"/>
          <TextBlock Text="PASSWORD" Style="{StaticResource FieldLabel}" Margin="0,10,0,4"/>
          <PasswordBox x:Name="pwdPassword" Style="{StaticResource InputPass}"
                       ToolTip="Password for -sa account"/>

          <CheckBox x:Name="chkSaveCredentials"
                    Content="Remember credentials this session"
                    Foreground="#7A8299" FontSize="10" FontFamily="Consolas"
                    Margin="0,10,0,0" IsChecked="True"/>

          <Separator Margin="0,18,0,18" Background="#1E2333"/>

          <!-- Probe Button -->
          <Button x:Name="btnProbe" Content="▶  PROBE COMPUTER"
                  Style="{StaticResource ActionBtn}"
                  Height="38" FontSize="12" FontWeight="Bold"/>

          <!-- Ping result -->
          <Border x:Name="pingResultBox" Background="#0D0F14" CornerRadius="4"
                  BorderBrush="#1E2333" BorderThickness="1"
                  Margin="0,10,0,0" Padding="10,8" Visibility="Collapsed">
            <StackPanel Orientation="Horizontal">
              <Ellipse x:Name="dotPing" Style="{StaticResource StatusDot}" Fill="#3D4560"/>
              <TextBlock x:Name="lblPingResult" Text="—" Foreground="#7A8299"
                         FontSize="11" FontFamily="Consolas" VerticalAlignment="Center"/>
            </StackPanel>
          </Border>

          <!-- History -->
          <Separator Margin="0,18,0,18" Background="#1E2333"/>
          <TextBlock Text="RECENT TARGETS" Style="{StaticResource SectionHead}"/>
          <ListBox x:Name="lstHistory"
                   Background="Transparent" BorderThickness="0"
                   Foreground="#7A8299" FontSize="11" FontFamily="Consolas"
                   MaxHeight="120" ScrollViewer.HorizontalScrollBarVisibility="Disabled">
            <ListBox.ItemContainerStyle>
              <Style TargetType="ListBoxItem">
                <Setter Property="Background" Value="Transparent"/>
                <Setter Property="Padding"    Value="4,3"/>
                <Setter Property="Foreground"  Value="#7A8299"/>
                <Setter Property="Cursor"      Value="Hand"/>
                <Style.Triggers>
                  <Trigger Property="IsMouseOver" Value="True">
                    <Setter Property="Background" Value="#1E2333"/>
                    <Setter Property="Foreground"  Value="#1A8FFF"/>
                  </Trigger>
                  <Trigger Property="IsSelected" Value="True">
                    <Setter Property="Background" Value="#1E2333"/>
                    <Setter Property="Foreground"  Value="#00D4FF"/>
                  </Trigger>
                </Style.Triggers>
              </Style>
            </ListBox.ItemContainerStyle>
          </ListBox>
          <Button x:Name="btnClearHistory" Content="Clear History"
                  Background="Transparent" Foreground="#3D4560"
                  BorderThickness="0" FontSize="10" FontFamily="Consolas"
                  Cursor="Hand" HorizontalAlignment="Left" Margin="4,4,0,0"/>

        </StackPanel>
      </Border>

      <!-- ── RIGHT PANEL ── -->
      <Grid Grid.Column="2">
        <Grid.RowDefinitions>
          <RowDefinition Height="Auto"/>  <!-- System info cards -->
          <RowDefinition Height="14"/>
          <RowDefinition Height="Auto"/>  <!-- Remote actions -->
          <RowDefinition Height="14"/>
          <RowDefinition Height="*"/>     <!-- Output log -->
        </Grid.RowDefinitions>

        <!-- ┄ SYSTEM INFO ┄ -->
        <Border Grid.Row="0" Background="#12151C" CornerRadius="8"
                BorderBrush="#1E2333" BorderThickness="1" Padding="18">
          <StackPanel>
            <TextBlock Text="SYSTEM INFORMATION" Style="{StaticResource SectionHead}"/>

            <!-- Row 1: Hostname, OS, Logged-in User -->
            <Grid>
              <Grid.ColumnDefinitions>
                <ColumnDefinition Width="*"/>
                <ColumnDefinition Width="*"/>
                <ColumnDefinition Width="*"/>
              </Grid.ColumnDefinitions>

              <Border Grid.Column="0" Background="#0D0F14" CornerRadius="6"
                      Padding="12,10" Margin="0,0,8,0">
                <StackPanel>
                  <TextBlock Text="HOSTNAME" Foreground="#3D4560" FontSize="9" FontFamily="Consolas"/>
                  <TextBlock x:Name="lblHostname" Text="—" Foreground="#E8EAF0"
                             FontSize="12" FontFamily="Consolas" FontWeight="Bold" Margin="0,4,0,0"
                             TextWrapping="Wrap"/>
                </StackPanel>
              </Border>

              <Border Grid.Column="1" Background="#0D0F14" CornerRadius="6"
                      Padding="12,10" Margin="0,0,8,0">
                <StackPanel>
                  <TextBlock Text="OPERATING SYSTEM" Foreground="#3D4560" FontSize="9" FontFamily="Consolas"/>
                  <TextBlock x:Name="lblOS" Text="—" Foreground="#E8EAF0"
                             FontSize="11" FontFamily="Consolas" FontWeight="Bold" Margin="0,4,0,0"
                             TextWrapping="Wrap"/>
                </StackPanel>
              </Border>

              <Border Grid.Column="2" Background="#0D0F14" CornerRadius="6"
                      Padding="12,10">
                <StackPanel>
                  <TextBlock Text="LOGGED-IN USER" Foreground="#3D4560" FontSize="9" FontFamily="Consolas"/>
                  <TextBlock x:Name="lblLoggedUser" Text="—" Foreground="#00D4FF"
                             FontSize="12" FontFamily="Consolas" FontWeight="Bold" Margin="0,4,0,0"
                             TextWrapping="Wrap"/>
                </StackPanel>
              </Border>
            </Grid>

            <!-- Row 2: IP, Free Disk, Free RAM -->
            <Grid Margin="0,8,0,0">
              <Grid.ColumnDefinitions>
                <ColumnDefinition Width="*"/>
                <ColumnDefinition Width="*"/>
                <ColumnDefinition Width="*"/>
              </Grid.ColumnDefinitions>

              <Border Grid.Column="0" Background="#0D0F14" CornerRadius="6"
                      Padding="12,10" Margin="0,0,8,0">
                <StackPanel>
                  <TextBlock Text="IP ADDRESS" Foreground="#3D4560" FontSize="9" FontFamily="Consolas"/>
                  <TextBlock x:Name="lblIP" Text="—" Foreground="#E8EAF0"
                             FontSize="11" FontFamily="Consolas" FontWeight="Bold" Margin="0,4,0,0"
                             TextWrapping="Wrap"/>
                </StackPanel>
              </Border>

              <Border Grid.Column="1" Background="#0D0F14" CornerRadius="6"
                      Padding="12,10" Margin="0,0,8,0">
                <StackPanel>
                  <TextBlock Text="FREE DISK (C:)" Foreground="#3D4560" FontSize="9" FontFamily="Consolas"/>
                  <TextBlock x:Name="lblDisk" Text="—" Foreground="#E8EAF0"
                             FontSize="11" FontFamily="Consolas" FontWeight="Bold" Margin="0,4,0,0"
                             TextWrapping="Wrap"/>
                </StackPanel>
              </Border>

              <Border Grid.Column="2" Background="#0D0F14" CornerRadius="6"
                      Padding="12,10">
                <StackPanel>
                  <TextBlock Text="FREE RAM" Foreground="#3D4560" FontSize="9" FontFamily="Consolas"/>
                  <TextBlock x:Name="lblRAM" Text="—" Foreground="#E8EAF0"
                             FontSize="11" FontFamily="Consolas" FontWeight="Bold" Margin="0,4,0,0"
                             TextWrapping="Wrap"/>
                </StackPanel>
              </Border>
            </Grid>

            <!-- Row 3: Domain, Uptime, Service Tag -->
            <Grid Margin="0,8,0,0">
              <Grid.ColumnDefinitions>
                <ColumnDefinition Width="*"/>
                <ColumnDefinition Width="*"/>
                <ColumnDefinition Width="*"/>
              </Grid.ColumnDefinitions>

              <Border Grid.Column="0" Background="#0D0F14" CornerRadius="6"
                      Padding="12,10" Margin="0,0,8,0">
                <StackPanel>
                  <TextBlock Text="DOMAIN" Foreground="#3D4560" FontSize="9" FontFamily="Consolas"/>
                  <TextBlock x:Name="lblDomain" Text="—" Foreground="#E8EAF0"
                             FontSize="11" FontFamily="Consolas" FontWeight="Bold" Margin="0,4,0,0"
                             TextWrapping="Wrap"/>
                </StackPanel>
              </Border>

              <Border Grid.Column="1" Background="#0D0F14" CornerRadius="6"
                      Padding="12,10" Margin="0,0,8,0">
                <StackPanel>
                  <TextBlock Text="UPTIME" Foreground="#3D4560" FontSize="9" FontFamily="Consolas"/>
                  <TextBlock x:Name="lblUptime" Text="—" Foreground="#E8EAF0"
                             FontSize="11" FontFamily="Consolas" FontWeight="Bold" Margin="0,4,0,0"
                             TextWrapping="Wrap"/>
                </StackPanel>
              </Border>

              <Border Grid.Column="2" Background="#0D0F14" CornerRadius="6"
                      Padding="12,10">
                <StackPanel>
                  <Grid>
                    <TextBlock Text="SERVICE TAG" Foreground="#3D4560" FontSize="9" FontFamily="Consolas"
                               VerticalAlignment="Center"/>
                    <Button x:Name="btnCopyTag" Content="⎘ copy"
                            HorizontalAlignment="Right" VerticalAlignment="Center"
                            Background="Transparent" BorderThickness="0"
                            Foreground="#3D4560" FontSize="9" FontFamily="Consolas"
                            Cursor="Hand" Padding="0"/>
                  </Grid>
                  <TextBlock x:Name="lblServiceTag" Text="—" Foreground="#FFB300"
                             FontSize="11" FontFamily="Consolas" FontWeight="Bold" Margin="0,4,0,0"
                             TextWrapping="Wrap"/>
                </StackPanel>
              </Border>
            </Grid>

          </StackPanel>
        </Border>

        <!-- ┄ REMOTE ACTIONS ┄ -->
        <Border Grid.Row="2" Background="#12151C" CornerRadius="8"
                BorderBrush="#1E2333" BorderThickness="1" Padding="18">
          <StackPanel>
            <TextBlock Text="REMOTE ACTIONS" Style="{StaticResource SectionHead}"/>

            <!-- Row 1: Control -->
            <WrapPanel Margin="0,0,0,10">
              <StackPanel Margin="0,0,0,6">
                <TextBlock Text="DESKTOP CONTROL" Foreground="#3D4560"
                           FontSize="9" FontFamily="Consolas" Margin="0,0,0,6"/>
                <WrapPanel>
                  <Button x:Name="btnRDP"      Content="⬛ RDP Connect"
                          Style="{StaticResource ActionBtn}" Margin="0,0,8,0" IsEnabled="False"/>
                  <Button x:Name="btnShadow"   Content="◈ Shadow Session"
                          Style="{StaticResource ActionBtn}" Margin="0,0,8,0" IsEnabled="False"
                          ToolTip="Shadow the active RDP session (requires admin)"/>
                  <Button x:Name="btnRemoteAssist" Content="⇆ Remote Assistance"
                          Style="{StaticResource ActionBtn}" Margin="0,0,8,0" IsEnabled="False"/>
                  <Button x:Name="btnConsoleView" Content="◉ Console View"
                          Style="{StaticResource GreenBtn}" Margin="0,0,8,0" IsEnabled="False"
                          ToolTip="Deploy agent and view physical console session (no user consent needed)"/>
                </WrapPanel>
              </StackPanel>
            </WrapPanel>

            <!-- Row 2: MMC Tools -->
            <StackPanel Margin="0,0,0,10">
              <TextBlock Text="MANAGEMENT TOOLS" Foreground="#3D4560"
                         FontSize="9" FontFamily="Consolas" Margin="0,0,0,6"/>
              <WrapPanel>
                <Button x:Name="btnCompMgmt"   Content="⚙ Computer Mgmt"
                        Style="{StaticResource ActionBtn}" Margin="0,0,8,0" IsEnabled="False"/>
                <Button x:Name="btnServices"    Content="▷ Services"
                        Style="{StaticResource ActionBtn}" Margin="0,0,8,0" IsEnabled="False"/>
                <Button x:Name="btnEventViewer" Content="📋 Event Viewer"
                        Style="{StaticResource ActionBtn}" Margin="0,0,8,0" IsEnabled="False"/>
                <Button x:Name="btnRegistry"    Content="⬡ Registry Editor"
                        Style="{StaticResource ActionBtn}" Margin="0,0,8,0" IsEnabled="False"/>
                <Button x:Name="btnDevMgr"      Content="⊞ Device Manager"
                        Style="{StaticResource ActionBtn}" Margin="0,0,8,0" IsEnabled="False"/>
              </WrapPanel>
            </StackPanel>

            <!-- Row 3: Power & User actions -->
            <Grid>
              <Grid.ColumnDefinitions>
                <ColumnDefinition Width="*"/>
                <ColumnDefinition Width="*"/>
                <ColumnDefinition Width="*"/>
              </Grid.ColumnDefinitions>

              <StackPanel Grid.Column="0" Margin="0,0,8,0">
                <TextBlock Text="POWER" Foreground="#3D4560"
                           FontSize="9" FontFamily="Consolas" Margin="0,0,0,6"/>
                <WrapPanel>
                  <Button x:Name="btnRestart"  Content="↺ Restart"
                          Style="{StaticResource AmberBtn}" Margin="0,0,8,0" IsEnabled="False"/>
                  <Button x:Name="btnShutdown" Content="⏻ Shutdown"
                          Style="{StaticResource DangerBtn}" Margin="0,0,0,0" IsEnabled="False"/>
                </WrapPanel>
              </StackPanel>

              <StackPanel Grid.Column="1" Margin="0,0,8,0">
                <TextBlock Text="USER SESSION" Foreground="#3D4560"
                           FontSize="9" FontFamily="Consolas" Margin="0,0,0,6"/>
                <WrapPanel>
                  <Button x:Name="btnLogoffUser" Content="⇤ Log Off User"
                          Style="{StaticResource AmberBtn}" Margin="0,0,8,0" IsEnabled="False"/>
                  <Button x:Name="btnMessage"    Content="✉ Send Message"
                          Style="{StaticResource ActionBtn}" Margin="0,0,0,0" IsEnabled="False"/>
                </WrapPanel>
              </StackPanel>

              <StackPanel Grid.Column="2">
                <TextBlock Text="REMOTE SHELL" Foreground="#3D4560"
                           FontSize="9" FontFamily="Consolas" Margin="0,0,0,6"/>
                <WrapPanel>
                  <Button x:Name="btnPSSession" Content="PS> PSRemote Shell"
                          Style="{StaticResource GreenBtn}" Margin="0,0,8,0" IsEnabled="False"/>
                  <Button x:Name="btnRunCmd"    Content="▶ Run Command"
                          Style="{StaticResource ActionBtn}" Margin="0,0,0,0" IsEnabled="False"/>
                </WrapPanel>
              </StackPanel>
            </Grid>
          </StackPanel>
        </Border>

        <!-- ┄ OUTPUT LOG ┄ -->
        <Border Grid.Row="4" Background="#12151C" CornerRadius="8"
                BorderBrush="#1E2333" BorderThickness="1" Padding="14">
          <Grid>
            <Grid.RowDefinitions>
              <RowDefinition Height="Auto"/>
              <RowDefinition Height="*"/>
            </Grid.RowDefinitions>

            <Grid Grid.Row="0" Margin="0,0,0,8">
              <TextBlock Text="ACTIVITY LOG" Style="{StaticResource SectionHead}" Margin="0"/>
              <StackPanel Orientation="Horizontal" HorizontalAlignment="Right" VerticalAlignment="Center">
                <Button x:Name="btnCopyLog" Content="⎘ Copy"
                        Background="Transparent" Foreground="#3D4560"
                        BorderThickness="0" FontSize="10" FontFamily="Consolas"
                        Cursor="Hand" Margin="0,0,10,0"/>
                <Button x:Name="btnClearLog" Content="Clear"
                        Background="Transparent" Foreground="#3D4560"
                        BorderThickness="0" FontSize="10" FontFamily="Consolas"
                        Cursor="Hand"/>
              </StackPanel>
            </Grid>

            <ScrollViewer Grid.Row="1" x:Name="logScroll"
                          VerticalScrollBarVisibility="Auto"
                          HorizontalScrollBarVisibility="Disabled">
              <TextBlock x:Name="txtLog"
                         Background="Transparent" Foreground="#7A8299"
                         FontFamily="Consolas" FontSize="11"
                         TextWrapping="Wrap" LineHeight="18"/>
            </ScrollViewer>
          </Grid>
        </Border>

      </Grid>
    </Grid>

    <!-- ══ STATUS BAR ══ -->
    <Border Grid.Row="2" Background="#0A0C10"
            BorderBrush="#1E2333" BorderThickness="0,1,0,0">
      <Grid Margin="16,0">
        <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
          <Ellipse x:Name="dotStatus" Style="{StaticResource StatusDot}" Fill="#3D4560"/>
          <TextBlock x:Name="lblStatus" Text="Ready — enter a computer name or IP address to begin"
                     Foreground="#3D4560" FontSize="10" FontFamily="Consolas"
                     VerticalAlignment="Center"/>
        </StackPanel>
        <TextBlock x:Name="lblVersion" Text="v2.0  ·  BTL Domain"
                   Foreground="#1E2333" FontSize="10" FontFamily="Consolas"
                   HorizontalAlignment="Right" VerticalAlignment="Center"/>
      </Grid>
    </Border>

  </Grid>
</Window>
'@

# ─────────────────────────────────────────────
#  PARSE XAML
# ─────────────────────────────────────────────
$reader = [System.Xml.XmlNodeReader]::new($XAML)
$Window = [Windows.Markup.XamlReader]::Load($reader)

# Bind named controls
$controls = @(
    'txtComputer','txtUsername','pwdPassword','chkSaveCredentials',
    'btnProbe','pingResultBox','dotPing','lblPingResult',
    'lstHistory','btnClearHistory',
    'lblHostname','lblOS','lblLoggedUser','lblUptime','lblIP','lblDisk','lblRAM','lblDomain','lblServiceTag','btnCopyTag',
    'btnRDP','btnShadow','btnRemoteAssist','btnConsoleView',
    'btnCompMgmt','btnServices','btnEventViewer','btnRegistry','btnDevMgr',
    'btnRestart','btnShutdown','btnLogoffUser','btnMessage',
    'btnPSSession','btnRunCmd',
    'txtLog','logScroll','btnClearLog','btnCopyLog',
    'lblStatus','dotStatus','lblCurrentUser','dotOnline','lblVersion'
)
$UI = @{}
foreach ($c in $controls) { $UI[$c] = $Window.FindName($c) }

# ─────────────────────────────────────────────
#  STATE
# ─────────────────────────────────────────────
$script:target    = ''
$script:cred      = $null
$script:history   = [System.Collections.Generic.List[string]]::new()
$script:probed    = $false

# Populate current user label
$UI['lblCurrentUser'].Text = "Running as: $env:USERDOMAIN\$env:USERNAME"

# ─────────────────────────────────────────────
#  HELPERS
# ─────────────────────────────────────────────

function Invoke-RemoteAssistance {
    # msra.exe was removed in Windows 11 22H2+.
    # Quick Assist (quickassist.exe) is the modern replacement.
    # Quick Assist note: /offerra is not supported — it opens locally and
    # the helper generates a code the remote user enters. Still the best
    # built-in option when msra is absent.
    param([string]$Target)

    $msra        = "$env:SystemRoot\System32\msra.exe"
    $quickAssist = "$env:SystemRoot\System32\quickassist.exe"

    if (Test-Path $msra) {
        Write-Log "Launching msra.exe /offerra to $Target" 'CMD'
        Start-Process $msra -ArgumentList "/offerra $Target"
        Write-Log "Remote Assistance offer sent to $Target" 'OK'
        Set-Status "Remote Assistance offer sent to $Target" '#00D4FF'

    } elseif (Test-Path $quickAssist) {
        Write-Log "msra.exe not found (removed in Win11 22H2+) — launching Quick Assist" 'WARN'
        Write-Log "Quick Assist: share the displayed code with the user on $Target" 'INFO'
        Start-Process $quickAssist
        Set-Status "Quick Assist launched — share the code with the user" '#00D4FF'
        [System.Windows.MessageBox]::Show(
            "msra.exe (Remote Assistance) was removed in Windows 11 22H2+.`n`n" +
            "Quick Assist has been launched instead.`n`n" +
            "Steps:`n" +
            "  1. Click 'Help someone' in Quick Assist`n" +
            "  2. Share the 6-digit code with $Target's user`n" +
            "  3. They enter it on their end — you get full control",
            'Quick Assist — Share Code With User',
            [System.Windows.MessageBoxButton]::OK,
            [System.Windows.MessageBoxImage]::Information)
    } else {
        Write-Log "Neither msra.exe nor quickassist.exe found on this machine" 'ERR'
        Set-Status "Remote Assistance tools not found" '#FF3D57'
        [System.Windows.MessageBox]::Show(
            "Remote Assistance tools not found on this machine.`n`n" +
            "Neither of these exist:`n" +
            "  • $msra`n" +
            "  • $quickAssist`n`n" +
            "Alternatives:`n" +
            "  • Install Quick Assist from the Microsoft Store`n" +
            "  • Use RDP Connect (full session, not view-only)`n" +
            "  • Use PSRemote Shell for command-line access",
            'Remote Assistance Unavailable',
            [System.Windows.MessageBoxButton]::OK,
            [System.Windows.MessageBoxImage]::Warning)
    }
}

function Write-Log {
    param([string]$Msg, [string]$Level = 'INFO')
    $ts     = Get-Date -Format 'HH:mm:ss'
    $prefix = switch ($Level) {
        'OK'   { '[  OK  ]' }
        'WARN' { '[ WARN ]' }
        'ERR'  { '[ ERR  ]' }
        'CMD'  { '[ CMD  ]' }
        default{ '[ INFO ]' }
    }
    $line   = "$ts  $prefix  $Msg`n"
    $UI['txtLog'].Dispatcher.Invoke([Action]{
        $UI['txtLog'].Text += $line
        $UI['logScroll'].ScrollToEnd()
    })
}

function Set-Status {
    param([string]$Msg, [string]$Color = '#3D4560')
    $UI['lblStatus'].Dispatcher.Invoke([Action]{
        $UI['lblStatus'].Text = $Msg
        $UI['dotStatus'].Fill = [Windows.Media.BrushConverter]::new().ConvertFromString($Color)
    })
}

function Enable-ActionButtons {
    param([bool]$State)
    $btns = @('btnRDP','btnShadow','btnRemoteAssist','btnConsoleView',
               'btnCompMgmt','btnServices','btnEventViewer','btnRegistry','btnDevMgr',
               'btnRestart','btnShutdown','btnLogoffUser','btnMessage',
               'btnPSSession','btnRunCmd')
    foreach ($b in $btns) {
        $UI[$b].Dispatcher.Invoke([Action]{ $UI[$b].IsEnabled = $State })
    }
}

function Get-Credential-FromUI {
    $user = $UI['txtUsername'].Dispatcher.Invoke([Func[string]]{ $UI['txtUsername'].Text.Trim() })
    $pass = $UI['pwdPassword'].Dispatcher.Invoke([Func[string]]{ $UI['pwdPassword'].Password })

    if ([string]::IsNullOrWhiteSpace($user)) { return $null }

    $secPass = ConvertTo-SecureString $pass -AsPlainText -Force
    return New-Object System.Management.Automation.PSCredential($user, $secPass)
}

function Add-History {
    param([string]$Target)
    if ($script:history -notcontains $Target) {
        $script:history.Insert(0, $Target)
        if ($script:history.Count -gt 15) { $script:history.RemoveAt($script:history.Count - 1) }
        $UI['lstHistory'].Dispatcher.Invoke([Action]{
            $UI['lstHistory'].Items.Clear()
            foreach ($h in $script:history) { [void]$UI['lstHistory'].Items.Add($h) }
        })
    }
}

function Reset-InfoCards {
    foreach ($lbl in @('lblHostname','lblOS','lblLoggedUser','lblUptime','lblIP','lblDisk','lblRAM','lblDomain','lblServiceTag')) {
        $UI[$lbl].Text = '—'
    }
}

# ─────────────────────────────────────────────
#  PROBE / SCAN
# ─────────────────────────────────────────────
function Invoke-ProbeComputer {
    $target = $UI['txtComputer'].Text.Trim()
    if ([string]::IsNullOrWhiteSpace($target)) {
        [System.Windows.MessageBox]::Show(
            'Please enter a computer name or IP address.',
            'Input Required',
            [System.Windows.MessageBoxButton]::OK,
            [System.Windows.MessageBoxImage]::Warning)
        return
    }

    $script:target = $target
    $script:cred   = Get-Credential-FromUI
    $script:probed = $false

    Enable-ActionButtons $false
    Reset-InfoCards
    Set-Status "Probing $target ..." '#FFB300'
    Write-Log "Starting probe of: $target"

    $UI['pingResultBox'].Visibility = 'Visible'
    $UI['lblPingResult'].Text       = 'Pinging...'
    $UI['dotPing'].Fill             = [Windows.Media.BrushConverter]::new().ConvertFromString('#3D4560')

    $capturedTarget = $script:target
    $capturedCred   = $script:cred
    $capturedUI     = $UI

    $rs = [runspacefactory]::CreateRunspace()
    $rs.ApartmentState = 'STA'
    $rs.ThreadOptions  = 'ReuseThread'
    $rs.Open()
    $rs.SessionStateProxy.SetVariable('capturedTarget', $capturedTarget)
    $rs.SessionStateProxy.SetVariable('capturedCred',   $capturedCred)
    $rs.SessionStateProxy.SetVariable('capturedUI',     $capturedUI)

    $ps = [powershell]::Create()
    $ps.Runspace = $rs

    [void]$ps.AddScript({

        # ── FIX: helpers defined INSIDE the runspace ──────────────────────────
        # Scriptblocks passed in from the outer scope lose their closure context
        # when executed across runspace boundaries.  Defining them here means
        # [Action]{} delegates they create are bound to THIS runspace's session
        # state, so $capturedUI, $logLine, $colorStr etc. are always in scope.
        # ─────────────────────────────────────────────────────────────────────
        function Write-RemoteLog {
            param([string]$Msg, [string]$Level = 'INFO')
            $ts      = Get-Date -Format 'HH:mm:ss'
            $prefix  = switch ($Level) {
                'OK'    { '[  OK  ]' }
                'WARN'  { '[ WARN ]' }
                'ERR'   { '[ ERR  ]' }
                'CMD'   { '[ CMD  ]' }
                default { '[ INFO ]' }
            }
            $logLine = "$ts  $prefix  $Msg`n"
            $capturedUI['txtLog'].Dispatcher.Invoke([Action]{
                $capturedUI['txtLog'].Text += $logLine
                $capturedUI['logScroll'].ScrollToEnd()
            })
        }

        function Set-RemoteStatus {
            param([string]$Msg, [string]$Color = '#3D4560')
            $statusMsg   = $Msg
            $statusColor = $Color
            $capturedUI['lblStatus'].Dispatcher.Invoke([Action]{
                $capturedUI['lblStatus'].Text = $statusMsg
                $capturedUI['dotStatus'].Fill = [Windows.Media.BrushConverter]::new().ConvertFromString($statusColor)
            })
        }

        try {

            # ── Ping ──────────────────────────────────────────────────────────
            $pingResult = Test-Connection -ComputerName $capturedTarget -Count 2 -Quiet -ErrorAction SilentlyContinue
            if ($pingResult) {
                $pingObj = Test-Connection -ComputerName $capturedTarget -Count 1 -ErrorAction SilentlyContinue
                $pingMs  = if ($pingObj) { $pingObj.ResponseTime } else { '?' }
                $pingTxt = "Online  ·  ${pingMs}ms"

                $capturedUI['dotPing'].Dispatcher.Invoke([Action]{
                    $capturedUI['dotPing'].Fill = [Windows.Media.BrushConverter]::new().ConvertFromString('#00E676')
                })
                $capturedUI['lblPingResult'].Dispatcher.Invoke([Action]{
                    $capturedUI['lblPingResult'].Text       = $pingTxt
                    $capturedUI['lblPingResult'].Foreground = [Windows.Media.BrushConverter]::new().ConvertFromString('#00E676')
                })
                Write-RemoteLog "Ping OK — ${pingMs}ms" 'OK'

            } else {
                $capturedUI['dotPing'].Dispatcher.Invoke([Action]{
                    $capturedUI['dotPing'].Fill = [Windows.Media.BrushConverter]::new().ConvertFromString('#FF3D57')
                })
                $capturedUI['lblPingResult'].Dispatcher.Invoke([Action]{
                    $capturedUI['lblPingResult'].Text       = 'Unreachable'
                    $capturedUI['lblPingResult'].Foreground = [Windows.Media.BrushConverter]::new().ConvertFromString('#FF3D57')
                })
                Write-RemoteLog  "Ping FAILED to $capturedTarget" 'ERR'
                Set-RemoteStatus "Cannot reach $capturedTarget — check name/IP or network" '#FF3D57'
                return
            }

            # ── WMI ───────────────────────────────────────────────────────────
            try {
                $wmiArgs = @{ ComputerName = $capturedTarget; ErrorAction = 'Stop' }
                if ($capturedCred) { $wmiArgs['Credential'] = $capturedCred }

                $os  = Get-WmiObject Win32_OperatingSystem @wmiArgs
                $cs  = Get-WmiObject Win32_ComputerSystem  @wmiArgs
                $dsk = Get-WmiObject Win32_LogicalDisk -Filter "DeviceID='C:'" @wmiArgs
                $bios = Get-WmiObject Win32_BIOS @wmiArgs

                $loggedUser = if ($cs.UserName) { $cs.UserName } else { '(No user logged on)' }
                $bootTime   = [Management.ManagementDateTimeConverter]::ToDateTime($os.LastBootUpTime)
                $uptime     = (Get-Date) - $bootTime
                $uptimeStr  = '{0}d {1}h {2}m' -f $uptime.Days, $uptime.Hours, $uptime.Minutes
                $freeGB     = [math]::Round($dsk.FreeSpace / 1GB, 1)
                $totGB      = [math]::Round($dsk.Size      / 1GB, 1)
                $diskStr    = "$freeGB GB free / $totGB GB"
                $freeRAMGB  = [math]::Round($os.FreePhysicalMemory / 1MB, 1)
                $totRAMGB   = [math]::Round($cs.TotalPhysicalMemory / 1GB, 1)
                $ramStr     = "$freeRAMGB GB free / $totRAMGB GB"
                $resolvedIP = try {
                    ([System.Net.Dns]::GetHostAddresses($capturedTarget) |
                        Where-Object { $_.AddressFamily -eq 'InterNetwork' } |
                        Select-Object -First 1).IPAddressToString
                } catch { $capturedTarget }
                $osCaption   = $os.Caption -replace 'Microsoft ', ''
                $domain      = $cs.Domain
                $hostname    = $cs.Name
                $serviceTag  = if ($bios.SerialNumber) { $bios.SerialNumber.Trim() } else { 'N/A' }
                $diskColor   = if ($freeGB -lt 10) { '#FF3D57' } elseif ($freeGB -lt 25) { '#FFB300' } else { '#E8EAF0' }

                # ── Update info cards (each value is a local var captured correctly) ──
                $capturedUI['lblHostname'].Dispatcher.Invoke([Action]{   $capturedUI['lblHostname'].Text  = $hostname   })
                $capturedUI['lblOS'].Dispatcher.Invoke([Action]{         $capturedUI['lblOS'].Text        = $osCaption  })
                $capturedUI['lblLoggedUser'].Dispatcher.Invoke([Action]{ $capturedUI['lblLoggedUser'].Text = $loggedUser })
                $capturedUI['lblUptime'].Dispatcher.Invoke([Action]{     $capturedUI['lblUptime'].Text    = $uptimeStr  })
                $capturedUI['lblIP'].Dispatcher.Invoke([Action]{         $capturedUI['lblIP'].Text        = $resolvedIP })
                $capturedUI['lblDisk'].Dispatcher.Invoke([Action]{
                    $capturedUI['lblDisk'].Text       = $diskStr
                    $capturedUI['lblDisk'].Foreground = [Windows.Media.BrushConverter]::new().ConvertFromString($diskColor)
                })
                $capturedUI['lblRAM'].Dispatcher.Invoke([Action]{        $capturedUI['lblRAM'].Text       = $ramStr      })
                $capturedUI['lblDomain'].Dispatcher.Invoke([Action]{     $capturedUI['lblDomain'].Text    = $domain      })
                $capturedUI['lblServiceTag'].Dispatcher.Invoke([Action]{ $capturedUI['lblServiceTag'].Text = $serviceTag })

                Write-RemoteLog "WMI OK — OS: $osCaption | User: $loggedUser | Uptime: $uptimeStr" 'OK'
                Set-RemoteStatus "$capturedTarget probed successfully" '#00E676'

                # ── Enable ALL buttons ──
                $capturedUI['btnRDP'].Dispatcher.Invoke([Action]{          $capturedUI['btnRDP'].IsEnabled          = $true })
                $capturedUI['btnShadow'].Dispatcher.Invoke([Action]{       $capturedUI['btnShadow'].IsEnabled       = $true })
                $capturedUI['btnRemoteAssist'].Dispatcher.Invoke([Action]{ $capturedUI['btnRemoteAssist'].IsEnabled = $true })
                $capturedUI['btnConsoleView'].Dispatcher.Invoke([Action]{   $capturedUI['btnConsoleView'].IsEnabled   = $true })
                $capturedUI['btnCompMgmt'].Dispatcher.Invoke([Action]{     $capturedUI['btnCompMgmt'].IsEnabled     = $true })
                $capturedUI['btnServices'].Dispatcher.Invoke([Action]{     $capturedUI['btnServices'].IsEnabled     = $true })
                $capturedUI['btnEventViewer'].Dispatcher.Invoke([Action]{  $capturedUI['btnEventViewer'].IsEnabled  = $true })
                $capturedUI['btnRegistry'].Dispatcher.Invoke([Action]{     $capturedUI['btnRegistry'].IsEnabled     = $true })
                $capturedUI['btnDevMgr'].Dispatcher.Invoke([Action]{       $capturedUI['btnDevMgr'].IsEnabled       = $true })
                $capturedUI['btnRestart'].Dispatcher.Invoke([Action]{      $capturedUI['btnRestart'].IsEnabled      = $true })
                $capturedUI['btnShutdown'].Dispatcher.Invoke([Action]{     $capturedUI['btnShutdown'].IsEnabled     = $true })
                $capturedUI['btnLogoffUser'].Dispatcher.Invoke([Action]{   $capturedUI['btnLogoffUser'].IsEnabled   = $true })
                $capturedUI['btnMessage'].Dispatcher.Invoke([Action]{      $capturedUI['btnMessage'].IsEnabled      = $true })
                $capturedUI['btnPSSession'].Dispatcher.Invoke([Action]{    $capturedUI['btnPSSession'].IsEnabled    = $true })
                $capturedUI['btnRunCmd'].Dispatcher.Invoke([Action]{       $capturedUI['btnRunCmd'].IsEnabled       = $true })

            } catch {
                # ── FIX: no foreach loop — individual dispatch calls only ──────
                # foreach ($b in @(...)) { [Action]{ $capturedUI[$b]... } } has
                # a classic loop-variable closure bug: $b is null inside [Action]
                # because the delegate is bound at definition time, not iteration time.
                # ─────────────────────────────────────────────────────────────
                $wmiErr = $_.Exception.Message
                Write-RemoteLog "WMI failed: $wmiErr" 'ERR'
                Set-RemoteStatus "WMI unavailable — check firewall / credentials" '#FF3D57'

                $capturedUI['btnRDP'].Dispatcher.Invoke([Action]{          $capturedUI['btnRDP'].IsEnabled          = $true })
                $capturedUI['btnRemoteAssist'].Dispatcher.Invoke([Action]{ $capturedUI['btnRemoteAssist'].IsEnabled = $true })
                $capturedUI['btnConsoleView'].Dispatcher.Invoke([Action]{   $capturedUI['btnConsoleView'].IsEnabled   = $true })
                $capturedUI['btnCompMgmt'].Dispatcher.Invoke([Action]{     $capturedUI['btnCompMgmt'].IsEnabled     = $true })
                $capturedUI['btnServices'].Dispatcher.Invoke([Action]{     $capturedUI['btnServices'].IsEnabled     = $true })
                $capturedUI['btnEventViewer'].Dispatcher.Invoke([Action]{  $capturedUI['btnEventViewer'].IsEnabled  = $true })
                $capturedUI['btnPSSession'].Dispatcher.Invoke([Action]{    $capturedUI['btnPSSession'].IsEnabled    = $true })
                $capturedUI['btnMessage'].Dispatcher.Invoke([Action]{      $capturedUI['btnMessage'].IsEnabled      = $true })
            }

            # ── History ──
            $histTarget = $capturedTarget
            $capturedUI['lstHistory'].Dispatcher.Invoke([Action]{
                if (-not $capturedUI['lstHistory'].Items.Contains($histTarget)) {
                    $capturedUI['lstHistory'].Items.Insert(0, $histTarget)
                    while ($capturedUI['lstHistory'].Items.Count -gt 15) {
                        $capturedUI['lstHistory'].Items.RemoveAt($capturedUI['lstHistory'].Items.Count - 1)
                    }
                }
            })

        } catch {
            $topErr = $_.Exception.Message
            Write-RemoteLog "Probe error: $topErr" 'ERR'
            Set-RemoteStatus "Probe failed — see activity log" '#FF3D57'
        } finally {
            $capturedUI['btnProbe'].Dispatcher.Invoke([Action]{ $capturedUI['btnProbe'].IsEnabled = $true })
        }
    })

    $UI['btnProbe'].IsEnabled = $false
    [void]$ps.BeginInvoke()
}

# ─────────────────────────────────────────────
#  ACTION HANDLERS
# ─────────────────────────────────────────────

# --- RDP ---
$UI['btnRDP'].Add_Click({
    Write-Log "Launching RDP to $($script:target)" 'CMD'
    $credUser = $UI['txtUsername'].Text.Trim()
    $mstscArgs = "/v:$($script:target)"
    if ($credUser) { $mstscArgs = "/v:$($script:target)" }
    try {
        if ($credUser) {
            # Pre-fill credentials via cmdkey
            $plainPass = $UI['pwdPassword'].Password
            if ($plainPass) {
                cmdkey /add:$script:target /user:$credUser /pass:$plainPass | Out-Null
                Write-Log "Credentials stored for RDP session" 'INFO'
            }
        }
        Start-Process "$env:SystemRoot\System32\mstsc.exe" -ArgumentList "/v:$($script:target)"
        Write-Log "RDP session launched to $($script:target)" 'OK'
        Set-Status "RDP launched to $($script:target)" '#00E676'
    } catch {
        Write-Log "Failed to launch RDP: $_" 'ERR'
    }
})

# --- Shadow Session ---
$UI['btnShadow'].Add_Click({
    $shadowTarget = $script:target
    $shadowCred   = $script:cred
    $capturedUI   = $UI
    # Resolve on UI thread — env vars are null inside runspaces
    $pathMstsc    = [System.IO.Path]::Combine($env:SystemRoot, 'System32', 'mstsc.exe')
    $pathMsra     = [System.IO.Path]::Combine($env:SystemRoot, 'System32', 'msra.exe')
    $pathQA       = [System.IO.Path]::Combine($env:SystemRoot, 'System32', 'quickassist.exe')

    Write-Log "Attempting to shadow session on $shadowTarget" 'CMD'

    # Disable button while working
    $UI['btnShadow'].IsEnabled = $false

    # ── Run everything on a background runspace so the UI stays live ──────────
    $rs = [runspacefactory]::CreateRunspace()
    $rs.ApartmentState = 'STA'
    $rs.ThreadOptions  = 'ReuseThread'
    $rs.Open()
    $rs.SessionStateProxy.SetVariable('shadowTarget', $shadowTarget)
    $rs.SessionStateProxy.SetVariable('shadowCred',   $shadowCred)
    $rs.SessionStateProxy.SetVariable('capturedUI',   $capturedUI)
    $rs.SessionStateProxy.SetVariable('pathMstsc',    $pathMstsc)
    $rs.SessionStateProxy.SetVariable('pathMsra',     $pathMsra)
    $rs.SessionStateProxy.SetVariable('pathQA',       $pathQA)

    $ps = [powershell]::Create()
    $ps.Runspace = $rs

    [void]$ps.AddScript({

        function Write-ShadowLog {
            param([string]$Msg, [string]$Level = 'INFO')
            $ts     = Get-Date -Format 'HH:mm:ss'
            $prefix = switch ($Level) {
                'OK'    { '[  OK  ]' } 'WARN' { '[ WARN ]' }
                'ERR'   { '[ ERR  ]' } 'CMD'  { '[ CMD  ]' }
                default { '[ INFO ]' }
            }
            $line = "$ts  $prefix  $Msg`n"
            $capturedUI['txtLog'].Dispatcher.Invoke([Action]{
                $capturedUI['txtLog'].Text += $line
                $capturedUI['logScroll'].ScrollToEnd()
            })
        }

        function Set-ShadowStatus {
            param([string]$Msg, [string]$Color = '#3D4560')
            $m = $Msg; $c = $Color
            $capturedUI['lblStatus'].Dispatcher.Invoke([Action]{
                $capturedUI['lblStatus'].Text = $m
                $capturedUI['dotStatus'].Fill = [Windows.Media.BrushConverter]::new().ConvertFromString($c)
            })
        }

        function Show-FallbackDialog {
            param([string]$Title, [string]$Body)
            $result = $null
            $capturedUI['txtLog'].Dispatcher.Invoke([Action]{
                $result = [System.Windows.MessageBox]::Show(
                    $Body, $Title,
                    [System.Windows.MessageBoxButton]::YesNo,
                    [System.Windows.MessageBoxImage]::Question)
            })
            return $result
        }

        try {

            # ── Step 1: Push registry key + gpupdate via Invoke-Command ──────────
            # The registry key alone is not enough — Windows caches the policy.
            # gpupdate /force flushes that cache so mstsc picks up Shadow=2 immediately
            # without needing a service restart (which would kick active sessions).
            # ─────────────────────────────────────────────────────────────────────
            Write-ShadowLog "Pushing shadow policy + running gpupdate on $shadowTarget ..." 'INFO'
            $policyOK = $false
            try {
                $invokeArgs = @{ ComputerName = $shadowTarget; ErrorAction = 'Stop' }
                if ($shadowCred) { $invokeArgs['Credential'] = $shadowCred }

                $gpResult = Invoke-Command @invokeArgs -ScriptBlock {
                    # 1) Write registry key
                    $regPath = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services'
                    if (-not (Test-Path $regPath)) { New-Item -Path $regPath -Force | Out-Null }
                    Set-ItemProperty -Path $regPath -Name 'Shadow' -Value 2 -Type DWord -Force

                    # 2) Force group policy refresh (computer policy only, no logoff needed)
                    $gp = & gpupdate.exe /force /target:computer 2>&1
                    return $gp -join ' '
                }
                Write-ShadowLog "Registry key set. gpupdate result: $gpResult" 'OK'
                $policyOK = $true

                # Give TermService a moment to re-read the refreshed policy
                Start-Sleep -Seconds 2

            } catch {
                Write-ShadowLog "Policy push failed (WinRM may be off): $($_.Exception.Message)" 'WARN'
                Write-ShadowLog "Attempting shadow anyway — may fail if policy not already set" 'WARN'
            }

            # ── Step 2: Parse session list — distinguish console vs RDP ─────────
            # mstsc /shadow ONLY works on RDP sessions (rdp-tcp#N).
            # Console sessions (physically at the machine) always return the
            # "version does not support shadowing" error regardless of policy.
            # query session columns: SESSIONNAME  USERNAME  ID  STATE  TYPE  DEVICE
            $sessionId   = $null
            $sessionName = $null
            $sessionUser = $null
            try {
                $rawSessions = query session /server:$shadowTarget 2>&1
                Write-ShadowLog "Sessions on ${shadowTarget}: $($rawSessions -join ' | ')" 'INFO'

                foreach ($line in $rawSessions) {
                    if ($line -match '(Active|Connected)') {
                        $id = ($line -split '\s+' | Where-Object { $_ -match '^\d+$' } | Select-Object -First 1)
                        if ($id) {
                            $sessionId   = $id
                            # Grab session name (first non-empty token) and username
                            $tokens      = $line -split '\s+' | Where-Object { $_ -ne '' }
                            $sessionName = $tokens[0]
                            $sessionUser = $tokens[1]
                            break
                        }
                    }
                }
            } catch {
                Write-ShadowLog "Session query failed: $($_.Exception.Message)" 'ERR'
            }

            if (-not $sessionId) {
                Write-ShadowLog "No active session found on $shadowTarget" 'WARN'
                Set-ShadowStatus "No session to shadow on $shadowTarget" '#FFB300'
                $r = $null
                $body = "No active session found on $shadowTarget.`n`nWould you like to send a Remote Assistance offer instead? (User must accept.)"
                $capturedUI['txtLog'].Dispatcher.Invoke([Action]{
                    $r = [System.Windows.MessageBox]::Show($body,'No Session',[System.Windows.MessageBoxButton]::YesNo,[System.Windows.MessageBoxImage]::Question)
                })
                if ($r -eq 'Yes') {
                    $msra = $pathMsra
                    $qa   = $pathQA
                    if (Test-Path $msra) {
                        Start-Process $msra -ArgumentList "/offerra $shadowTarget"
                        Write-ShadowLog "Remote Assistance offer sent to $shadowTarget" 'OK'
                        Set-ShadowStatus "Remote Assistance offer sent to $shadowTarget" '#00D4FF'
                    } elseif (Test-Path $qa) {
                        Start-Process $qa
                        Write-ShadowLog "Quick Assist launched (msra.exe not available on Win11 22H2+)" 'OK'
                        Set-ShadowStatus "Quick Assist launched — share the code with the user" '#00D4FF'
                    } else {
                        Write-ShadowLog "No remote assistance tool found (msra.exe or quickassist.exe)" 'ERR'
                    }
                    Write-ShadowLog "Remote Assistance offer sent to $shadowTarget" 'OK'
                    Set-ShadowStatus "Remote Assistance offer sent to $shadowTarget" '#00D4FF'
                }
                return
            }

            # ── Console session detected — mstsc /shadow won't work ───────────
            # Shadow only works on rdp-tcp#N sessions. Console sessions
            # (session name = "console") always produce the "version does not
            # support shadowing" error even on Enterprise with correct policy.
            # Route straight to Remote Assistance with a clear explanation.
            if ($sessionName -eq 'console') {
                Write-ShadowLog "Session $sessionId is a CONSOLE session ($sessionUser) — mstsc shadow not supported" 'WARN'
                Write-ShadowLog "Routing to Remote Assistance (only option for console sessions)" 'INFO'
                Set-ShadowStatus "Console session — using Remote Assistance" '#FFB300'

                $r = $null
                $body = "$sessionUser is logged in at the physical console on $shadowTarget.`n`n" +
                        "RDP shadowing (mstsc /shadow) only works on RDP sessions — it cannot`n" +
                        "shadow a user sitting directly at the machine.`n`n" +
                        "Remote Assistance works for both console AND RDP sessions.`n" +
                        "The user will see a one-time accept prompt on their screen.`n`n" +
                        "Send Remote Assistance offer now?"
                $capturedUI['txtLog'].Dispatcher.Invoke([Action]{
                    $r = [System.Windows.MessageBox]::Show($body,'Console Session — Use Remote Assistance',[System.Windows.MessageBoxButton]::YesNo,[System.Windows.MessageBoxImage]::Information)
                })
                if ($r -eq 'Yes') {
                    $msra = $pathMsra
                    $qa   = $pathQA
                    if (Test-Path $msra) {
                        Start-Process $msra -ArgumentList "/offerra $shadowTarget"
                        Write-ShadowLog "Remote Assistance offer sent to $shadowTarget" 'OK'
                        Set-ShadowStatus "Remote Assistance offer sent to $shadowTarget" '#00D4FF'
                    } elseif (Test-Path $qa) {
                        Start-Process $qa
                        Write-ShadowLog "Quick Assist launched (msra.exe not available on Win11 22H2+)" 'OK'
                        Set-ShadowStatus "Quick Assist launched — share the code with the user" '#00D4FF'
                    } else {
                        Write-ShadowLog "No remote assistance tool found (msra.exe or quickassist.exe)" 'ERR'
                    }
                    Write-ShadowLog "Remote Assistance offer sent to $shadowTarget" 'OK'
                    Set-ShadowStatus "Remote Assistance offer sent to $shadowTarget" '#00D4FF'
                }
                return
            }

            # ── Step 3: Launch shadow ────────────────────────────────────────────
            Write-ShadowLog "Launching shadow for session $sessionId on $shadowTarget" 'CMD'
            Set-ShadowStatus "Connecting shadow to $shadowTarget ..." '#FFB300'

            try {
                $proc = Start-Process $pathMstsc `
                    -ArgumentList "/shadow:$sessionId /v:$shadowTarget /control /noConsentPrompt" `
                    -PassThru -ErrorAction Stop

                # Wait briefly — if mstsc exits immediately it means it errored
                Start-Sleep -Seconds 3
                if ($proc.HasExited) {
                    throw "mstsc exited immediately (exit code $($proc.ExitCode)) — shadow policy may not have applied yet"
                }

                Write-ShadowLog "Shadow active — session $sessionId on $shadowTarget (PID $($proc.Id))" 'OK'
                Set-ShadowStatus "Shadowing session $sessionId on $shadowTarget" '#00D4FF'

            } catch {
                $shadowErr = $_.Exception.Message
                Write-ShadowLog "Shadow failed: $shadowErr" 'ERR'
                Set-ShadowStatus "Shadow failed — see log" '#FF3D57'

                # ── Final fallback: Remote Assistance ────────────────────────────
                $r = $null
                $body = "Shadow failed on $shadowTarget.`n`n" +
                        "Error: $shadowErr`n`n" +
                        "This typically means Windows RDS shadowing is not supported`n" +
                        "on this machine (blocked by domain policy or OS edition).`n`n" +
                        "Use Remote Assistance instead? (User will see an accept prompt.)"
                $capturedUI['txtLog'].Dispatcher.Invoke([Action]{
                    $r = [System.Windows.MessageBox]::Show($body,'Shadow Failed',[System.Windows.MessageBoxButton]::YesNo,[System.Windows.MessageBoxImage]::Warning)
                })
                if ($r -eq 'Yes') {
                    $msra = $pathMsra
                    $qa   = $pathQA
                    if (Test-Path $msra) {
                        Start-Process $msra -ArgumentList "/offerra $shadowTarget"
                        Write-ShadowLog "Remote Assistance offer sent to $shadowTarget" 'OK'
                        Set-ShadowStatus "Remote Assistance offer sent to $shadowTarget" '#00D4FF'
                    } elseif (Test-Path $qa) {
                        Start-Process $qa
                        Write-ShadowLog "Quick Assist launched (msra.exe not available on Win11 22H2+)" 'OK'
                        Set-ShadowStatus "Quick Assist launched — share the code with the user" '#00D4FF'
                    } else {
                        Write-ShadowLog "No remote assistance tool found (msra.exe or quickassist.exe)" 'ERR'
                    }
                    Write-ShadowLog "Remote Assistance offer sent to $shadowTarget" 'OK'
                    Set-ShadowStatus "Remote Assistance offer sent to $shadowTarget" '#00D4FF'
                }
            }

        } catch {
            Write-ShadowLog "Shadow handler error: $($_.Exception.Message)" 'ERR'
        } finally {
            $capturedUI['btnShadow'].Dispatcher.Invoke([Action]{ $capturedUI['btnShadow'].IsEnabled = $true })
        }
    })

    [void]$ps.BeginInvoke()
})

# --- Remote Assistance ---
$UI['btnRemoteAssist'].Add_Click({
    Invoke-RemoteAssistance -Target $script:target
})

# --- Computer Management ---
$UI['btnCompMgmt'].Add_Click({
    Write-Log "Opening Computer Management for $($script:target)" 'CMD'
    Start-Process "$env:SystemRoot\System32\compmgmt.msc" -ArgumentList "/computer:$script:target"
})

# --- Services ---
$UI['btnServices'].Add_Click({
    Write-Log "Opening Services for $($script:target)" 'CMD'
    Start-Process "$env:SystemRoot\System32\services.msc" -ArgumentList "/computer=$script:target"
})

# --- Event Viewer ---
$UI['btnEventViewer'].Add_Click({
    Write-Log "Opening Event Viewer for $($script:target)" 'CMD'
    Start-Process "$env:SystemRoot\System32\eventvwr.msc" -ArgumentList "/computer=$script:target"
})

# --- Registry Editor ---
$UI['btnRegistry'].Add_Click({
    $result = [System.Windows.MessageBox]::Show(
        "You are about to open Registry Editor connected to:`n$($script:target)`n`nProceed with caution — remote registry edits are immediate.`n`nContinue?",
        'Remote Registry', [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Warning)

    if ($result -ne 'Yes') { return }

    Write-Log "Opening Remote Registry for $($script:target)" 'CMD'

    $regTarget   = $script:target
    $regCred     = $script:cred
    $capturedUI  = $UI
    # Resolve paths HERE on the UI thread — $env:SystemRoot is null inside runspaces
    $pathRegedit = [System.IO.Path]::Combine($env:SystemRoot, 'regedit.exe')
    $pathRegExe  = [System.IO.Path]::Combine($env:SystemRoot, 'System32', 'reg.exe')

    $rs = [runspacefactory]::CreateRunspace()
    $rs.ApartmentState = 'STA'
    $rs.ThreadOptions  = 'ReuseThread'
    $rs.Open()
    $rs.SessionStateProxy.SetVariable('regTarget',    $regTarget)
    $rs.SessionStateProxy.SetVariable('regCred',      $regCred)
    $rs.SessionStateProxy.SetVariable('capturedUI',   $capturedUI)
    $rs.SessionStateProxy.SetVariable('pathRegedit',  $pathRegedit)
    $rs.SessionStateProxy.SetVariable('pathRegExe',   $pathRegExe)

    $ps = [powershell]::Create()
    $ps.Runspace = $rs

    [void]$ps.AddScript({

        function Write-RegLog {
            param([string]$Msg, [string]$Level = 'INFO')
            $ts     = Get-Date -Format 'HH:mm:ss'
            $prefix = switch ($Level) {
                'OK'  { '[  OK  ]' } 'WARN' { '[ WARN ]' }
                'ERR' { '[ ERR  ]' } default { '[ INFO ]' }
            }
            $line = "$ts  $prefix  $Msg`n"
            $capturedUI['txtLog'].Dispatcher.Invoke([Action]{
                $capturedUI['txtLog'].Text += $line
                $capturedUI['logScroll'].ScrollToEnd()
            })
        }

        try {
            # ── Start RemoteRegistry service on target if not running ─────────
            try {
                $svcArgs = @{ ComputerName = $regTarget; ErrorAction = 'Stop' }
                if ($regCred) { $svcArgs['Credential'] = $regCred }
                $svc = Get-WmiObject Win32_Service -Filter "Name='RemoteRegistry'" @svcArgs
                if ($svc.State -ne 'Running') {
                    $svc.StartService() | Out-Null
                    Start-Sleep -Seconds 2
                    Write-RegLog "RemoteRegistry service started on $regTarget" 'OK'
                } else {
                    Write-RegLog "RemoteRegistry already running on $regTarget" 'OK'
                }
            } catch {
                Write-RegLog "Could not start RemoteRegistry service: $($_.Exception.Message)" 'WARN'
                Write-RegLog "Regedit will still open — connect manually via File > Connect Network Registry" 'INFO'
            }

            # ── Pre-connect via reg.exe so regedit opens already pointed at target ──
            # This maps HKLM and HKU of the remote machine into the local regedit view.
            try {
                $regExe = $pathRegExe
                & $regExe connect "\\$regTarget" 2>&1 | Out-Null
                Write-RegLog "Registry connected to \\$regTarget" 'OK'
            } catch {
                Write-RegLog "reg connect failed (non-fatal): $($_.Exception.Message)" 'WARN'
            }

            # ── Launch regedit ────────────────────────────────────────────────
            $regedit = $pathRegedit
            Start-Process $regedit
            Write-RegLog "Regedit launched — navigate to \\$regTarget under HKEY_LOCAL_MACHINE" 'OK'

            $capturedUI['lblStatus'].Dispatcher.Invoke([Action]{
                $capturedUI['lblStatus'].Text = "Registry Editor opened for $regTarget"
                $capturedUI['dotStatus'].Fill = [Windows.Media.BrushConverter]::new().ConvertFromString('#00D4FF')
            })

        } catch {
            Write-RegLog "Registry Editor failed: $($_.Exception.Message)" 'ERR'
        }
    })

    [void]$ps.BeginInvoke()
})

# --- Device Manager ---
$UI['btnDevMgr'].Add_Click({
    Write-Log "Opening Device Manager for $($script:target)" 'CMD'
    Start-Process "$env:SystemRoot\System32\devmgmt.msc" -ArgumentList "/computer=$script:target"
})

# --- Restart ---
$UI['btnRestart'].Add_Click({
    $result = [System.Windows.MessageBox]::Show(
        "Restart $($script:target)?`n`nAll unsaved work on the remote machine will be lost.",
        'Confirm Restart', [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Warning)
    if ($result -eq 'Yes') {
        Write-Log "Sending restart to $($script:target)" 'CMD'
        try {
            $args = @{ ComputerName = $script:target; Force = $true; ErrorAction = 'Stop' }
            if ($script:cred) { $args['Credential'] = $script:cred }
            Restart-Computer @args
            Write-Log "$($script:target) restart initiated" 'OK'
            Set-Status "$($script:target) — restart sent" '#FFB300'
        } catch {
            Write-Log "Restart failed: $_" 'ERR'
        }
    }
})

# --- Shutdown ---
$UI['btnShutdown'].Add_Click({
    $result = [System.Windows.MessageBox]::Show(
        "SHUT DOWN $($script:target)?`n`nThis will immediately power off the remote machine.",
        'Confirm Shutdown', [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Warning)
    if ($result -eq 'Yes') {
        Write-Log "Sending shutdown to $($script:target)" 'CMD'
        try {
            $wmiArgs = @{ ComputerName = $script:target; ErrorAction = 'Stop' }
            if ($script:cred) { $wmiArgs['Credential'] = $script:cred }
            (Get-WmiObject Win32_OperatingSystem @wmiArgs).Win32Shutdown(5) | Out-Null
            Write-Log "$($script:target) shutdown initiated" 'OK'
            Set-Status "$($script:target) — shutdown sent" '#FF3D57'
        } catch {
            Write-Log "Shutdown failed: $_" 'ERR'
        }
    }
})

# --- Log Off User ---
$UI['btnLogoffUser'].Add_Click({
    $loggedUser = $UI['lblLoggedUser'].Text
    if ($loggedUser -eq '—' -or $loggedUser -eq '(No user logged on)') {
        [System.Windows.MessageBox]::Show('No logged-on user detected.','Log Off',[System.Windows.MessageBoxButton]::OK,[System.Windows.MessageBoxImage]::Information)
        return
    }
    $result = [System.Windows.MessageBox]::Show(
        "Log off $loggedUser from $($script:target)?","Confirm Log Off",
        [System.Windows.MessageBoxButton]::YesNo,[System.Windows.MessageBoxImage]::Warning)
    if ($result -eq 'Yes') {
        Write-Log "Logging off $loggedUser from $($script:target)" 'CMD'

        $loTarget    = $script:target
        $loUser      = $loggedUser
        $capturedUI  = $UI

        $rs = [runspacefactory]::CreateRunspace(); $rs.ApartmentState = 'STA'; $rs.ThreadOptions = 'ReuseThread'; $rs.Open()
        $rs.SessionStateProxy.SetVariable('loTarget',   $loTarget)
        $rs.SessionStateProxy.SetVariable('loUser',     $loUser)
        $rs.SessionStateProxy.SetVariable('capturedUI', $capturedUI)
        $ps = [powershell]::Create(); $ps.Runspace = $rs
        [void]$ps.AddScript({
            function Write-LoLog { param([string]$M,[string]$L='INFO')
                $line = "$(Get-Date -f 'HH:mm:ss')  $(switch($L){'OK'{'[  OK  ]'}'ERR'{'[ ERR  ]'}'WARN'{'[ WARN ]'}default{'[ INFO ]'}})  $M`n"
                $capturedUI['txtLog'].Dispatcher.Invoke([Action]{ $capturedUI['txtLog'].Text += $line; $capturedUI['logScroll'].ScrollToEnd() })
            }
            try {
                $sessions    = query session /server:$loTarget 2>&1
                $sessionLine = $sessions | Where-Object { $_ -match [regex]::Escape($loUser.Split('\')[-1]) }
                $sid         = ($sessionLine -split '\s+') | Where-Object { $_ -match '^\d+$' } | Select-Object -First 1
                if ($sid) {
                    logoff $sid /server:$loTarget
                    Write-LoLog "Logoff sent for session $sid on $loTarget" 'OK'
                } else {
                    Write-LoLog "Could not resolve session ID for $loUser on $loTarget" 'WARN'
                }
            } catch { Write-LoLog "Logoff failed: $($_.Exception.Message)" 'ERR' }
        })
        [void]$ps.BeginInvoke()
    }
})

# --- Send Message ---
$UI['btnMessage'].Add_Click({
    $msg = [Microsoft.VisualBasic.Interaction]::InputBox(
        "Message to send to $($script:target):", "Send Pop-up Message", "This computer requires attention. Please contact IT support.")
    if ($msg) {
        Write-Log "Sending message to $($script:target): $msg" 'CMD'

        $msgTarget   = $script:target
        $msgCred     = $script:cred
        $msgText     = $msg
        $capturedUI  = $UI
        $pathMsgExe  = [System.IO.Path]::Combine($env:SystemRoot, 'System32', 'msg.exe')

        $rs = [runspacefactory]::CreateRunspace(); $rs.ApartmentState = 'STA'; $rs.ThreadOptions = 'ReuseThread'; $rs.Open()
        $rs.SessionStateProxy.SetVariable('msgTarget',  $msgTarget)
        $rs.SessionStateProxy.SetVariable('msgCred',    $msgCred)
        $rs.SessionStateProxy.SetVariable('msgText',    $msgText)
        $rs.SessionStateProxy.SetVariable('capturedUI', $capturedUI)
        $rs.SessionStateProxy.SetVariable('pathMsgExe', $pathMsgExe)
        $ps = [powershell]::Create(); $ps.Runspace = $rs
        [void]$ps.AddScript({
            function Write-MsgLog { param([string]$M,[string]$L='INFO')
                $line = "$(Get-Date -f 'HH:mm:ss')  $(switch($L){'OK'{'[  OK  ]'}'ERR'{'[ ERR  ]'}'WARN'{'[ WARN ]'}default{'[ INFO ]'}})  $M`n"
                $capturedUI['txtLog'].Dispatcher.Invoke([Action]{ $capturedUI['txtLog'].Text += $line; $capturedUI['logScroll'].ScrollToEnd() })
            }
            try {
                $invokeArgs = @{ ComputerName = $msgTarget; ScriptBlock = [scriptblock]::Create("msg * '$msgText'"); ErrorAction = 'Stop' }
                if ($msgCred) { $invokeArgs['Credential'] = $msgCred }
                Invoke-Command @invokeArgs
                Write-MsgLog "Message delivered to $msgTarget" 'OK'
            } catch {
                try {
                    & $pathMsgExe * /server:$msgTarget $msgText
                    Write-MsgLog "Message sent via msg.exe to $msgTarget" 'OK'
                } catch { Write-MsgLog "Message delivery failed: $($_.Exception.Message)" 'ERR' }
            }
        })
        [void]$ps.BeginInvoke()
    }
})

# --- PS Remote Shell ---
$UI['btnPSSession'].Add_Click({
    Write-Log "Opening PS remote shell on $($script:target)" 'CMD'
    try {
        $credUser = $UI['txtUsername'].Text.Trim()
        $cmdArgs  = "-NoExit -Command `"Enter-PSSession -ComputerName $($script:target)"
        if ($credUser) {
            # Build credential inline
            $cmdArgs += " -Credential (Get-Credential -UserName '$credUser' -Message 'Authenticate to $($script:target)')"
        }
        $cmdArgs += "`""
        Start-Process "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe" -ArgumentList $cmdArgs
        Write-Log "PS remote shell launched for $($script:target)" 'OK'
    } catch {
        Write-Log "PSSession launch failed: $_" 'ERR'
    }
})

# --- Run Command ---
$UI['btnRunCmd'].Add_Click({
    $cmd = [Microsoft.VisualBasic.Interaction]::InputBox(
        "Enter PowerShell command to run on $($script:target):",
        "Remote Command", "Get-Process | Sort-Object CPU -Descending | Select-Object -First 10")
    if ([string]::IsNullOrWhiteSpace($cmd)) { return }

    Write-Log "Running on $($script:target): $cmd" 'CMD'

    $rcTarget    = $script:target
    $rcCred      = $script:cred
    $rcCmd       = $cmd
    $capturedUI  = $UI

    $rs = [runspacefactory]::CreateRunspace(); $rs.ApartmentState = 'STA'; $rs.ThreadOptions = 'ReuseThread'; $rs.Open()
    $rs.SessionStateProxy.SetVariable('rcTarget',   $rcTarget)
    $rs.SessionStateProxy.SetVariable('rcCred',     $rcCred)
    $rs.SessionStateProxy.SetVariable('rcCmd',      $rcCmd)
    $rs.SessionStateProxy.SetVariable('capturedUI', $capturedUI)
    $ps = [powershell]::Create(); $ps.Runspace = $rs
    [void]$ps.AddScript({
        function Write-RcLog { param([string]$M,[string]$L='INFO')
            $line = "$(Get-Date -f 'HH:mm:ss')  $(switch($L){'OK'{'[  OK  ]'}'ERR'{'[ ERR  ]'}'WARN'{'[ WARN ]'}default{'[ INFO ]'}})  $M`n"
            $capturedUI['txtLog'].Dispatcher.Invoke([Action]{ $capturedUI['txtLog'].Text += $line; $capturedUI['logScroll'].ScrollToEnd() })
        }
        try {
            $invokeArgs = @{ ComputerName = $rcTarget; ScriptBlock = [scriptblock]::Create($rcCmd); ErrorAction = 'Stop' }
            if ($rcCred) { $invokeArgs['Credential'] = $rcCred }
            $output = Invoke-Command @invokeArgs | Out-String
            Write-RcLog "Result from ${rcTarget}:`n$output" 'OK'
        } catch { Write-RcLog "Remote command failed: $($_.Exception.Message)" 'ERR' }
    })
    [void]$ps.BeginInvoke()
})

# --- Probe Button ---
$UI['btnProbe'].Add_Click({ Invoke-ProbeComputer })

# --- Enter key on computer input ---
$UI['txtComputer'].Add_KeyDown({
    if ($_.Key -eq 'Return') { Invoke-ProbeComputer }
})

# --- History click to load ---
$UI['lstHistory'].Add_SelectionChanged({
    $sel = $UI['lstHistory'].SelectedItem
    if ($sel) { $UI['txtComputer'].Text = $sel }
})

# --- Clear history ---
$UI['btnClearHistory'].Add_Click({
    $script:history.Clear()
    $UI['lstHistory'].Items.Clear()
})

# --- Clear log ---
$UI['btnClearLog'].Add_Click({ $UI['txtLog'].Text = '' })

# --- Copy Activity Log ---
$UI['btnCopyLog'].Add_Click({
    $text = $UI['txtLog'].Text
    if (-not [string]::IsNullOrWhiteSpace($text)) {
        [System.Windows.Clipboard]::SetText($text)
        $UI['btnCopyLog'].Content    = '✓ Copied'
        $UI['btnCopyLog'].Foreground = [Windows.Media.BrushConverter]::new().ConvertFromString('#00E676')
        $t = [System.Windows.Threading.DispatcherTimer]::new()
        $t.Interval = [TimeSpan]::FromSeconds(1.5)
        $t.Add_Tick({
            $UI['btnCopyLog'].Content    = '⎘ Copy'
            $UI['btnCopyLog'].Foreground = [Windows.Media.BrushConverter]::new().ConvertFromString('#3D4560')
            $t.Stop()
        })
        $t.Start()
    }
})

# --- Copy Service Tag ---
$UI['btnCopyTag'].Add_Click({
    $tag = $UI['lblServiceTag'].Text
    if ($tag -and $tag -ne '—') {
        [System.Windows.Clipboard]::SetText($tag)
        # Brief visual feedback — flash the button text
        $UI['btnCopyTag'].Content    = '✓ copied'
        $UI['btnCopyTag'].Foreground = [Windows.Media.BrushConverter]::new().ConvertFromString('#00E676')
        $timer = [System.Windows.Threading.DispatcherTimer]::new()
        $timer.Interval = [TimeSpan]::FromSeconds(1.5)
        $timer.Add_Tick({
            $UI['btnCopyTag'].Content    = '⎘ copy'
            $UI['btnCopyTag'].Foreground = [Windows.Media.BrushConverter]::new().ConvertFromString('#3D4560')
            $timer.Stop()
        })
        $timer.Start()
        Write-Log "Service tag copied to clipboard: $tag" 'OK'
    }
})




# Writes the viewer PS1 to disk. Called from Dispatcher.Invoke (safe, no Write-Log).

# ─────────────────────────────────────────────
#  CONSOLE VIEW — RUNS IN-PROCESS ON STA THREAD
# ─────────────────────────────────────────────
# On Server 2016 via RDP, child processes launched with Start-Process
# run in a restricted desktop context where WPF Application.Run() returns
# immediately. The only reliable fix: run the viewer on a NEW STA THREAD
# inside the SAME process, which already has the correct window station.

function Start-ViewerThread {
    param([string]$AgentUrl, [string]$Target,
          [System.Management.Automation.PSCredential]$Credential)

    $thr = [System.Threading.Thread]::new([System.Threading.ThreadStart]{
        try {
            # Agent connection params
            $frameUrl = "$AgentUrl/frame"
            $inputUrl = "$AgentUrl/input"
            $stopUrl  = "$AgentUrl/stop"

            # Screen dims
            $remW=1920; $remH=1080
            try {
                $raw = (New-Object System.Net.WebClient).DownloadString("$AgentUrl/info").Trim()
                if($raw -match '^(\d+)x(\d+)$'){$remW=[int]$Matches[1];$remH=[int]$Matches[2]}
            } catch {}

            # Build XAML
            [xml]$x = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Background="#0D0F14" FontFamily="Consolas"
        WindowStyle="SingleBorderWindow" ResizeMode="CanResize"
        Title="Console View">
  <Grid>
    <Grid.RowDefinitions>
      <RowDefinition Height="36"/>
      <RowDefinition Height="*"/>
      <RowDefinition Height="24"/>
    </Grid.RowDefinitions>
    <Border Grid.Row="0" Background="#12151C" BorderBrush="#1E2333" BorderThickness="0,0,0,1">
      <StackPanel Orientation="Horizontal" Margin="10,0" VerticalAlignment="Center">
        <TextBlock x:Name="lblTitle" Foreground="#1A8FFF" FontWeight="Bold" FontSize="12"
                   VerticalAlignment="Center" Margin="0,0,20,0"/>
        <TextBlock Text="Quality:" Foreground="#7A8299" FontSize="10" VerticalAlignment="Center" Margin="0,0,6,0"/>
        <Slider x:Name="sldQ" Minimum="20" Maximum="95" Value="65" Width="80"
                VerticalAlignment="Center" Margin="0,0,12,0"/>
        <TextBlock x:Name="lblFps" Text="-- fps" Foreground="#7A8299" FontSize="10"
                   VerticalAlignment="Center" Margin="0,0,20,0"/>
        <CheckBox x:Name="chkCtrl" Content="Enable Control" Foreground="#7A8299"
                  FontSize="10" VerticalAlignment="Center" IsChecked="True"/>
        <Button x:Name="btnDisc" Content="X  Disconnect" Margin="20,0,0,0"
                Background="#CC2233" Foreground="White" BorderThickness="0"
                Padding="10,4" FontFamily="Consolas" FontSize="10" Cursor="Hand"/>
      </StackPanel>
    </Border>
    <Border Grid.Row="1" Background="#000">
      <Image x:Name="imgScr" Stretch="Uniform" Cursor="Cross"
             RenderOptions.BitmapScalingMode="LowQuality"/>
    </Border>
    <Border Grid.Row="2" Background="#0A0C10" BorderBrush="#1E2333" BorderThickness="0,1,0,0">
      <TextBlock x:Name="lblSt" Text="Connecting..." Foreground="#3D4560"
                 FontSize="9" Margin="10,0" VerticalAlignment="Center"/>
    </Border>
  </Grid>
</Window>
"@
            $r   = [System.Xml.XmlNodeReader]::new($x)
            $win = [Windows.Markup.XamlReader]::Load($r)
            $win.Title  = "Console View -- $Target"
            $win.Width  = 1024; $win.Height = 680

            $img  = $win.FindName('imgScr')
            $st   = $win.FindName('lblSt')
            $fpsL = $win.FindName('lblFps')
            $qsl  = $win.FindName('sldQ')
            $ctlC = $win.FindName('chkCtrl')
            $disc = $win.FindName('btnDisc')
            $lblTitle = $win.FindName('lblTitle')
            $titleText = "Console View  *  $Target"
            $win.Dispatcher.Invoke([Action]{ $lblTitle.Text = $titleText })

            $running = $true
            $quality = 65
            $inputQ  = [System.Collections.Concurrent.ConcurrentQueue[string]]::new()

            $qsl.Add_ValueChanged({ $quality=[int]$qsl.Value })
            $disc.Add_Click({ $running=$false; $win.Close() })
            $win.Add_Closing({
                $running=$false
                # Shut down THIS thread's dispatcher so Dispatcher.Run() returns
                [System.Windows.Threading.Dispatcher]::CurrentDispatcher.InvokeShutdown()
            })

            # Coord mapper
            $fnMap = {
                param($ctrl,$rW,$rH,$ex,$ey)
                $aW=$ctrl.ActualWidth;$aH=$ctrl.ActualHeight
                if($aW -le 0 -or $aH -le 0){return $null}
                $ia=$rW/$rH;$ca=$aW/$aH
                if($ia -gt $ca){$rW2=$aW;$rH2=$aW/$ia;$ox=0;$oy=($aH-$rH2)/2}
                else{$rH2=$aH;$rW2=$aH*$ia;$oy=0;$ox=($aW-$rW2)/2}
                $rx=[int](($ex-$ox)*($rW/$rW2));$ry=[int](($ey-$oy)*($rH/$rH2))
                if($rx-lt 0-or $rx-gt $rW-or $ry-lt 0-or $ry-gt $rH){return $null}
                return @($rx,$ry)
            }

            $img.Add_MouseMove(({if($ctlC.IsChecked){$p=$_.GetPosition($img);$c=&$fnMap $img $remW $remH $p.X $p.Y;if($c){$inputQ.Enqueue("move|$($c[0])|$($c[1])")}}}.GetNewClosure()))
            $img.Add_MouseLeftButtonDown(({if($ctlC.IsChecked){$p=$_.GetPosition($img);$c=&$fnMap $img $remW $remH $p.X $p.Y;if($c){$inputQ.Enqueue("click|1|$($c[0])|$($c[1])")}}}.GetNewClosure()))
            $img.Add_MouseRightButtonDown(({if($ctlC.IsChecked){$p=$_.GetPosition($img);$c=&$fnMap $img $remW $remH $p.X $p.Y;if($c){$inputQ.Enqueue("rclick|$($c[0])|$($c[1])")}}}.GetNewClosure()))
            $img.Add_MouseWheel(({if($ctlC.IsChecked){$d=if($_.Delta-gt 0){1}else{-1};$inputQ.Enqueue("scroll|$d")}}.GetNewClosure()))
            $win.Add_KeyDown(({if($ctlC.IsChecked){$inputQ.Enqueue("key|$([int]$_.Key)|0")}}.GetNewClosure()))
            $win.Add_KeyUp(({if($ctlC.IsChecked){$inputQ.Enqueue("key|$([int]$_.Key)|2")}}.GetNewClosure()))

            # MTA fetch thread
            $disp = $win.Dispatcher
            $fc=0; $lt=[DateTime]::Now
            $ft=[System.Threading.Thread]::new(([System.Threading.ThreadStart]{
                $wc=[System.Net.WebClient]::new()
                while($running){
                    $cmd=$null
                    while($inputQ.TryDequeue([ref]$cmd)){
                        try{$wc.Headers['Content-Type']='text/plain';$wc.UploadString($inputUrl,$cmd)}catch{}
                    }
                    try{
                        $q=$quality
                        $bytes=$wc.DownloadData("${frameUrl}?q=$q")
                        if($bytes -ne $null -and $bytes.Length -gt 50){
                            $ms=[System.IO.MemoryStream]::new($bytes)
                            $bmp=[System.Windows.Media.Imaging.BitmapImage]::new()
                            $bmp.BeginInit();$bmp.StreamSource=$ms
                            $bmp.CacheOption=[System.Windows.Media.Imaging.BitmapCacheOption]::OnLoad
                            $bmp.EndInit();$bmp.Freeze();$ms.Dispose()
                            $fc++;$el=([DateTime]::Now-$lt).TotalSeconds
                            $fs=$null
                            if($el-ge 1){$fs="$([math]::Round($fc/$el,1)) fps";$fc=0;$lt=[DateTime]::Now}
                            $b=$bmp;$fss=$fs;$qv=$q
                            if(-not $disp.HasShutdownStarted){
                                try{$disp.BeginInvoke(
                                    [System.Windows.Threading.DispatcherPriority]::Render,
                                    ({
                                        $img.Source=$b
                                        $st.Text="Live  *  $Target  *  Q:${qv}%"
                                        $st.Foreground=[Windows.Media.BrushConverter]::new().ConvertFromString('#00E676')
                                        if($fss){$fpsL.Text=$fss}
                                    } -as [Action]))|Out-Null}catch{}
                            }
                        }
                    }catch{
                        $em=$_.Exception.Message
                        if(-not $disp.HasShutdownStarted){
                            try{$disp.BeginInvoke(
                                [System.Windows.Threading.DispatcherPriority]::Normal,
                                ({
                                    $st.Text="Error: $em"
                                    $st.Foreground=[Windows.Media.BrushConverter]::new().ConvertFromString('#FF3D57')
                                } -as [Action]))|Out-Null}catch{}
                        }
                        [System.Threading.Thread]::Sleep(1000)
                    }
                    [System.Threading.Thread]::Sleep(120)
                }
                $wc.Dispose()
                try{(New-Object System.Net.WebClient).DownloadString($stopUrl)}catch{}
            }.GetNewClosure()))
            $ft.IsBackground=$true
            $ft.SetApartmentState([System.Threading.ApartmentState]::MTA)
            $ft.Start()

            # Use Show() + Dispatcher.Run() instead of ShowDialog()
            # ShowDialog() interacts with Application.Current which causes the main app to close
            # Dispatcher.Run() is self-contained on this thread with no Application dependency
            $win.Show()
            [System.Windows.Threading.Dispatcher]::Run()
            $running=$false
            [System.Threading.Thread]::Sleep(300)

            # Cleanup agent on remote machine
            try {
                $ca=@{ComputerName=$Target;ErrorAction='SilentlyContinue'}
                if($Credential){$ca['Credential']=$Credential}
                Invoke-Command @ca -ScriptBlock {
                    Get-WmiObject Win32_Process -Filter "Name='powershell.exe'" |
                        Where-Object{$_.CommandLine -like '*BTLAgent*'} |
                        ForEach-Object{$_.Terminate()|Out-Null}
                    netsh advfirewall firewall delete rule name="BTLConsoleViewAgent" | Out-Null
                    netsh http delete urlacl url="http://+:52631/" 2>&1 | Out-Null
                    Remove-Item 'C:\Windows\Temp\BTLAgent' -Recurse -Force -ErrorAction SilentlyContinue
                }
            } catch {}

        } catch {
            [System.Windows.MessageBox]::Show("Viewer Error:`n$($_.Exception.Message)",'Error')
        }
    })
    $thr.SetApartmentState([System.Threading.ApartmentState]::STA)
    $thr.IsBackground = $true
    $thr.Start()
}

#  CONSOLE VIEW — BUTTON HANDLER
# ─────────────────────────────────────────────
$UI['btnConsoleView'].Add_Click({
    try {
    $cvTarget   = $script:target
    $cvCred     = $script:cred
    $capturedUI = $UI
    $agentPort  = 52631

    if ([string]::IsNullOrWhiteSpace($cvTarget)) { return }

    Write-Log "Console View: deploying agent to $cvTarget ..." 'CMD'
    $UI['btnConsoleView'].IsEnabled = $false
    Set-Status "Deploying Console View agent to $cvTarget ..." '#FFB300'

    # Serialize Start-ViewerThread as text so it can be recreated inside the worker runspace
    # Dispatcher.Invoke actions born in the worker runspace resolve names in that runspace's scope
    $viewerFnText = ${function:Start-ViewerThread}.ToString()

    $rs = [runspacefactory]::CreateRunspace()
    $rs.ApartmentState = 'STA'; $rs.ThreadOptions = 'ReuseThread'; $rs.Open()
    $rs.SessionStateProxy.SetVariable('cvTarget',     $cvTarget)
    $rs.SessionStateProxy.SetVariable('cvCred',       $cvCred)
    $rs.SessionStateProxy.SetVariable('capturedUI',   $capturedUI)
    $rs.SessionStateProxy.SetVariable('agentPort',    $agentPort)
    $rs.SessionStateProxy.SetVariable('viewerFnText', $viewerFnText)

    $psJob = [powershell]::Create(); $psJob.Runspace = $rs
    [void]$psJob.AddScript({

        # Recreate Start-ViewerThread inside this runspace so Dispatcher.Invoke can find it by name
        . ([scriptblock]::Create("function Start-ViewerThread { $viewerFnText }"))

        function Write-CvLog { param([string]$M,[string]$L='INFO')
            $line="$(Get-Date -f 'HH:mm:ss')  $(switch($L){'OK'{'[  OK  ]'}'ERR'{'[ ERR  ]'}'WARN'{'[ WARN ]'}default{'[ INFO ]'}})  $M`n"
            $capturedUI['txtLog'].Dispatcher.Invoke([Action]{
                $capturedUI['txtLog'].Text+=$line
                $capturedUI['logScroll'].ScrollToEnd()
            })
        }
        function Set-CvStatus { param([string]$M,[string]$C='#3D4560')
            $m=$M;$c=$C
            $capturedUI['lblStatus'].Dispatcher.Invoke([Action]{
                $capturedUI['lblStatus'].Text=$m
                $capturedUI['dotStatus'].Fill=[Windows.Media.BrushConverter]::new().ConvertFromString($c)
            })
        }

        try {
            $invokeArgs=@{ComputerName=$cvTarget;ErrorAction='Stop'}
            if($cvCred){$invokeArgs['Credential']=$cvCred}

            # Step 1: firewall
            Write-CvLog "Opening firewall port $agentPort on $cvTarget ..." 'INFO'
            Invoke-Command @invokeArgs -ScriptBlock {
                param($p)
                netsh advfirewall firewall delete rule name="BTLConsoleViewAgent" | Out-Null
                netsh advfirewall firewall add rule name="BTLConsoleViewAgent" dir=in action=allow protocol=TCP localport=$p | Out-Null
            } -ArgumentList $agentPort

            # Step 2: write agent PS1 on remote machine
            Write-CvLog "Writing agent script to $cvTarget ..." 'INFO'
            $sr = Invoke-Command @invokeArgs -ScriptBlock {
                param($port)
                $dir='C:\Windows\Temp\BTLAgent'; $scr="$dir\agent.ps1"
                if(-not(Test-Path $dir)){New-Item -ItemType Directory -Path $dir -Force|Out-Null}
                $sdPath=[System.Reflection.Assembly]::LoadWithPartialName('System.Drawing').Location
                $c=@'
Add-Type -AssemblyName System.Drawing
$sdPath=[System.Reflection.Assembly]::LoadWithPartialName('System.Drawing').Location
Add-Type @"
using System; using System.Drawing; using System.Drawing.Imaging;
using System.IO; using System.Net; using System.Runtime.InteropServices;
public class CVAgent {
    [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
    [DllImport("user32.dll")] public static extern IntPtr GetDesktopWindow();
    [DllImport("user32.dll")] public static extern IntPtr GetDC(IntPtr h);
    [DllImport("user32.dll")] public static extern int ReleaseDC(IntPtr h,IntPtr dc);
    [DllImport("gdi32.dll")]  public static extern IntPtr CreateCompatibleDC(IntPtr dc);
    [DllImport("gdi32.dll")]  public static extern IntPtr CreateCompatibleBitmap(IntPtr dc,int w,int h);
    [DllImport("gdi32.dll")]  public static extern IntPtr SelectObject(IntPtr dc,IntPtr o);
    [DllImport("gdi32.dll")]  public static extern bool BitBlt(IntPtr d,int dx,int dy,int dw,int dh,IntPtr s,int sx,int sy,uint op);
    [DllImport("gdi32.dll")]  public static extern bool DeleteObject(IntPtr h);
    [DllImport("gdi32.dll")]  public static extern bool DeleteDC(IntPtr dc);
    [DllImport("user32.dll")] public static extern int GetSystemMetrics(int i);
    [DllImport("user32.dll")] public static extern uint SendInput(uint n,INPUT[] inp,int sz);
    [DllImport("user32.dll")] public static extern bool SetCursorPos(int x,int y);
    [DllImport("user32.dll")] public static extern IntPtr OpenInputDesktop(uint f,bool i,uint a);
    [DllImport("user32.dll")] public static extern IntPtr OpenDesktop(string n,uint f,bool i,uint a);
    [DllImport("user32.dll")] public static extern bool SetThreadDesktop(IntPtr h);
    [DllImport("user32.dll")] public static extern bool CloseDesktop(IntPtr h);
    [StructLayout(LayoutKind.Sequential)] public struct INPUT{public uint type;public IU u;}
    [StructLayout(LayoutKind.Explicit)]   public struct IU{[FieldOffset(0)]public MI mi;[FieldOffset(0)]public KI ki;}
    [StructLayout(LayoutKind.Sequential)] public struct MI{public int dx,dy,data;public uint flags,time;public IntPtr ex;}
    [StructLayout(LayoutKind.Sequential)] public struct KI{public ushort vk,sc;public uint flags,time;public IntPtr ex;}
    public static void Init(){
        SetProcessDPIAware();
        IntPtr hd=OpenInputDesktop(0,false,0x00FF);
        if(hd==IntPtr.Zero) hd=OpenDesktop("Default",0,false,0x00FF);
        if(hd!=IntPtr.Zero){SetThreadDesktop(hd);CloseDesktop(hd);}
    }
    public static byte[] Cap(long q){
        int W=GetSystemMetrics(0),H=GetSystemMetrics(1);
        if(W<=0||H<=0){W=1920;H=1080;}
        IntPtr desk=GetDesktopWindow();
        if(desk==IntPtr.Zero) return null;
        IntPtr src=GetDC(desk);
        if(src==IntPtr.Zero) return null;
        IntPtr mem=CreateCompatibleDC(src);
        IntPtr bmp=CreateCompatibleBitmap(src,W,H);
        if(bmp==IntPtr.Zero){DeleteDC(mem);ReleaseDC(desk,src);return null;}
        IntPtr old=SelectObject(mem,bmp);
        BitBlt(mem,0,0,W,H,src,0,0,0xCC0020u); SelectObject(mem,old);
        try{
            using(var b=Image.FromHbitmap(bmp)){
                DeleteObject(bmp);DeleteDC(mem);ReleaseDC(desk,src);
                var ep=new EncoderParameters(1);ep.Param[0]=new EncoderParameter(Encoder.Quality,q);
                ImageCodecInfo ci=null;foreach(var c in ImageCodecInfo.GetImageEncoders())if(c.MimeType=="image/jpeg")ci=c;
                using(var ms=new MemoryStream()){b.Save(ms,ci,ep);return ms.ToArray();}
            }
        }catch{ try{DeleteObject(bmp);}catch{} try{DeleteDC(mem);}catch{} try{ReleaseDC(desk,src);}catch{} return null; }
    }
    public static int W(){return GetSystemMetrics(0);}
    public static int H(){return GetSystemMetrics(1);}
    public static void Mse(uint f,int x=-1,int y=-1,int d=0){
        if(x>=0)SetCursorPos(x,y);
        var a=new INPUT[1];a[0].type=0u;a[0].u.mi.flags=f;a[0].u.mi.data=d;
        SendInput(1u,a,System.Runtime.InteropServices.Marshal.SizeOf(typeof(INPUT)));
    }
    public static void Kbd(ushort vk,uint f){
        var a=new INPUT[1];a[0].type=1u;a[0].u.ki.vk=vk;a[0].u.ki.flags=f;
        SendInput(1u,a,System.Runtime.InteropServices.Marshal.SizeOf(typeof(INPUT)));
    }
}
"@ -Language CSharp -ReferencedAssemblies $sdPath
[CVAgent]::Init()
$port=__PORT__
netsh http delete urlacl url="http://+:$port/" | Out-Null
netsh http add urlacl url="http://+:$port/" user="NT AUTHORITY\SYSTEM" | Out-Null
$hl=New-Object System.Net.HttpListener
$hl.Prefixes.Add("http://+:$port/")
$hl.Start()
while($true){
  $ctx=$hl.GetContext(); $p=$ctx.Request.Url.AbsolutePath
  try{
    if($p -eq '/frame'){
      $q=65;try{$q=[int]$ctx.Request.QueryString['q']}catch{}
      $b=[CVAgent]::Cap($q)
      if($b -ne $null){
        $ctx.Response.ContentType='image/jpeg'
        $ctx.Response.ContentLength64=$b.Length
        $ctx.Response.OutputStream.Write($b,0,$b.Length)
      } else {
        $ctx.Response.StatusCode=204
      }
    }elseif($p -eq '/info'){
      $w=[CVAgent]::W();$h=[CVAgent]::H();$s="${w}x${h}"
      $b=[Text.Encoding]::UTF8.GetBytes($s)
      $ctx.Response.ContentType='text/plain'
      $ctx.Response.ContentLength64=$b.Length
      $ctx.Response.OutputStream.Write($b,0,$b.Length)
    }elseif($p -eq '/input'){
      $body=(New-Object IO.StreamReader($ctx.Request.InputStream)).ReadToEnd()
      $pt=$body -split '\|'
      switch($pt[0]){
        'move'  {[CVAgent]::Mse(0x0001,[int]$pt[1],[int]$pt[2])}
        'click' {$x=[int]$pt[2];$y=[int]$pt[3];[CVAgent]::Mse(0x0001,$x,$y);if($pt[1]-eq'1'){[CVAgent]::Mse(0x0002);[CVAgent]::Mse(0x0004)}else{[CVAgent]::Mse(0x0008);[CVAgent]::Mse(0x0010)}}
        'rclick'{[CVAgent]::Mse(0x0001,[int]$pt[1],[int]$pt[2]);[CVAgent]::Mse(0x0008);[CVAgent]::Mse(0x0010)}
        'scroll'{[CVAgent]::Mse(0x0800,-1,-1,[int]$pt[1]*120)}
        'key'   {[CVAgent]::Kbd([ushort]$pt[1],[uint]$pt[2])}
      }
      $ctx.Response.StatusCode=200
    }elseif($p -eq '/stop'){
      $ctx.Response.StatusCode=200;$ctx.Response.Close();$hl.Stop();break
    }
  }catch{}
  try{$ctx.Response.Close()}catch{}
}
'@
                $c=$c -replace '__PORT__',$port
                [IO.File]::WriteAllText($scr,$c,[Text.Encoding]::UTF8)
                if(Test-Path $scr){"OK:$scr"}else{"ERROR:write"}
            } -ArgumentList $agentPort

            if($sr -notlike 'OK:*'){Write-CvLog "Write failed: $sr" 'ERR';return}
            $scriptPath=$sr -replace '^OK:',''
            Write-CvLog "Agent script written: $scriptPath" 'OK'

            # Step 3: launch via WMI Win32_Process.Create (SYSTEM, Session 0)
            Write-CvLog "Launching agent via WMI on $cvTarget ..." 'INFO'
            $psExe='C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe'
            $lr = Invoke-Command @invokeArgs -ScriptBlock {
                param($ps,$scr,$port)
                Get-WmiObject Win32_Process -Filter "Name='powershell.exe'" |
                    Where-Object{$_.CommandLine -like '*BTLAgent*'} |
                    ForEach-Object{$_.Terminate()|Out-Null}
                $cmd="$ps -ExecutionPolicy Bypass -NonInteractive -WindowStyle Hidden -File `"$scr`""
                $wmi=[wmiclass]'Win32_Process'; $r=$wmi.Create($cmd)
                if($r.ReturnValue -ne 0){return "ERROR:wmi=$($r.ReturnValue)"}
                $procId2=$r.ProcessId
                $ok=$false
                for($i=0;$i -lt 12;$i++){
                    Start-Sleep -Seconds 1
                    if(netstat -ano | Select-String ":$port.*LISTEN"){$ok=$true;break}
                }
                "listening=$ok|pid=$procId2"
            } -ArgumentList $psExe,$scriptPath,$agentPort

            Write-CvLog "Launch: $lr" 'INFO'
            if($lr -like 'ERROR:*'){Write-CvLog "WMI failed: $lr" 'ERR';return}

            # Step 4: verify
            $agentUrl="http://$($cvTarget):$agentPort"
            $connected=$false
            for($i=1;$i -le 5;$i++){
                try{
                    $raw2=(New-Object System.Net.WebClient).DownloadString("$agentUrl/info").Trim()
                    Write-CvLog "Agent OK — screen: $raw2" 'OK'
                    Set-CvStatus "Console View connected to $cvTarget" '#00E676'
                    $connected=$true; break
                }catch{
                    Write-CvLog "Attempt $i/5: $($_.Exception.Message)" 'WARN'
                    Start-Sleep -Seconds 2
                }
            }
            if(-not $connected){
                Write-CvLog "Agent unreachable" 'ERR'
                Set-CvStatus "Console View agent unreachable" '#FF3D57'; return
            }

            # Step 5: call Start-ViewerThread by name on the main UI dispatcher
            # Never use & $fn across runspace boundaries — the function object doesn't survive
            $u=$agentUrl; $t=$cvTarget; $c=$cvCred
            $capturedUI['txtLog'].Dispatcher.Invoke([Action]{
                $ts = Get-Date -Format 'HH:mm:ss'
                $capturedUI['txtLog'].Text += "$ts  [  OK  ]  Console Viewer starting for $t`n"
                $capturedUI['logScroll'].ScrollToEnd()
                $capturedUI['lblStatus'].Text = "Starting Console Viewer for $t"
                $capturedUI['dotStatus'].Fill = [Windows.Media.BrushConverter]::new().ConvertFromString('#00D4FF')
                Start-ViewerThread -AgentUrl $u -Target $t -Credential $c
            })

        } catch {
            Write-CvLog "Console View error: $($_.Exception.Message)" 'ERR'
            Set-CvStatus "Console View failed" '#FF3D57'
        } finally {
            $capturedUI['btnConsoleView'].Dispatcher.Invoke([Action]{
                $capturedUI['btnConsoleView'].IsEnabled=$true
            })
        }
    })
    [void]$psJob.BeginInvoke()
    } catch {
        [System.Windows.MessageBox]::Show(
            "Console View failed:`n$($_.Exception.Message)",
            'Console View Error'
        )
        Write-Log "Console View failed: $($_.Exception.Message)" 'ERR'
        Set-Status "Console View failed" '#FF3D57'
        $UI['btnConsoleView'].IsEnabled = $true
    }
})

# ─────────────────────────────────────────────
#  AUTO-FILL -sa SUFFIX
# ─────────────────────────────────────────────
if ($UI['txtUsername'].Text -eq '') {
    $saUser = "BTL\$($env:USERNAME -replace '-sa$','')-sa"
    $UI['txtUsername'].Text = $saUser
    Write-Log "Pre-filled -sa account: $saUser" 'INFO'
}

Write-Log "BTL Remote Administration Console initialized" 'OK'
Write-Log "Domain: $env:USERDNSDOMAIN  |  Workstation: $env:COMPUTERNAME" 'INFO'

# ─────────────────────────────────────────────
#  LAUNCH WINDOW
# ─────────────────────────────────────────────
$Window.Dispatcher.Invoke([Action]{
    if ([System.Windows.Application]::Current) {
        [System.Windows.Application]::Current.ShutdownMode =
            [System.Windows.ShutdownMode]::OnExplicitShutdown
    }
})
[void]$Window.ShowDialog()
try {
    if ([System.Windows.Application]::Current) {
        $Window.Dispatcher.Invoke([Action]{
            [System.Windows.Application]::Current.Shutdown()
        })
    }
} catch { }