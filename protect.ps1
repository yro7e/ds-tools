# yro7e | DS
# Opens one DS tool, from its link or from a USB stick. The tool is encrypted. This file asks for the password
# and opens the tool in memory. Windows can still write the opened text to its PowerShell log on that PC.
# build.ps1 turns the Arabic text into \uXXXX, because this file must stay ASCII for irm | iex.
$DSCode = & {
    $ErrorActionPreference = 'Stop'
    $name = 'DS-Protect-1.1.0.dat'
    $ar = { param([string]$x) [regex]::Unescape($x) }
    $say = { param([string]$x) Add-Type -AssemblyName System.Windows.Forms; [void][Windows.Forms.MessageBox]::Show($x, 'yro7e | DS', 'OK', 'Information', 'Button1', 'RtlReading, RightAlign') }
    # A PC that restricts PowerShell cannot run the tool, and only a plain console can still say so there
    $stop = '/c title yro7e - DS & echo This PC restricts PowerShell, so the tool cannot open here. & pause'
    if ($PSCommandPath -and $ExecutionContext.SessionState.LanguageMode -ne 'FullLanguage') { Start-Process cmd.exe -ArgumentList $stop; return }
    # From a USB stick the encrypted file is next to this one
    $here = if ($PSCommandPath -and [IO.File]::Exists((Join-Path (Split-Path $PSCommandPath) $name))) { $PSCommandPath }

    if (-not $DSGo) {
        # The tool gets its own 64-bit Windows PowerShell, as administrator
        $x86 = [Environment]::Is64BitOperatingSystem -and -not [Environment]::Is64BitProcess
        $ps = "$env:SystemRoot\$(if ($x86) { 'Sysnative' } else { 'System32' })\WindowsPowerShell\v1.0\powershell.exe"
        $run = if ($here) { "& '$([Management.Automation.Language.CodeGeneration]::EscapeSingleQuotedStringContent($here))'" } else { "[Net.ServicePointManager]::SecurityProtocol = 'Tls12'; iex (irm -UseBasicParsing -TimeoutSec 20 'https://yro7e.github.io/ds-tools/protect.ps1')" }
        $go = "$(if (-not $x86) { '$DSGo = 1; if ($ExecutionContext.SessionState.LanguageMode -ne ''FullLanguage'') { Start-Process cmd.exe -ArgumentList ''' + $stop + '''; return }; ' })try { $run } catch { Add-Type -AssemblyName System.Windows.Forms; [void][Windows.Forms.MessageBox]::Show(`$_.Exception.Message, 'yro7e | DS') }"
        $a = "-NoProfile -ExecutionPolicy Bypass -STA -Command `"$go`""
        Write-Host 'yro7e | DS - Windows will ask for permission, press Yes. Then write the password.'
        # Windows cannot ask for permission for a Sysnative path, so the 64-bit copy starts first and asks by itself
        try { if ($x86) { Start-Process $ps -WindowStyle Hidden -ArgumentList $a } else { Start-Process $ps -Verb RunAs -WindowStyle Hidden -ArgumentList $a } }
        catch { & $say ((& $ar '\u0645\u0627 \u0627\u0634\u062A\u063A\u0644\u062A \u0627\u0644\u0623\u062F\u0627\u0629. \u0644\u0627\u0632\u0645 \u062A\u0636\u063A\u0637 \u00AB\u0646\u0639\u0645\u00BB \u0644\u0645\u0627 \u064A\u0633\u0623\u0644\u0643 \u0648\u064A\u0646\u062F\u0648\u0632 \u0639\u0646 \u0627\u0644\u0635\u0644\u0627\u062D\u064A\u0629.') + "`n`n" + $_.Exception.Message) }
        return
    }

    $me = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
    if (-not $me.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { & $say (& $ar '\u0645\u0627 \u0627\u0634\u062A\u063A\u0644\u062A \u0627\u0644\u0623\u062F\u0627\u0629\u060C \u0644\u0623\u0646 \u0647\u0627\u0644\u062D\u0633\u0627\u0628 \u0645\u0648 \u0645\u0633\u0624\u0648\u0644 \u0639\u0644\u0649 \u0627\u0644\u062C\u0647\u0627\u0632. \u0627\u0641\u062A\u062D\u0647\u0627 \u0645\u0646 \u062D\u0633\u0627\u0628 \u0645\u0633\u0624\u0648\u0644.'); return }
    try {
        [byte[]]$data = if ($here) { [IO.File]::ReadAllBytes((Join-Path (Split-Path $here) $name)) } else {
            # Short limits, because nothing is on the screen yet
            $q = [Net.WebRequest]::Create('https://yro7e.github.io/ds-tools/DS-Protect-1.1.0.dat'); $q.Timeout = 20000; $q.ReadWriteTimeout = 20000; $m = New-Object IO.MemoryStream
            $answer = $q.GetResponse(); try { $answer.GetResponseStream().CopyTo($m) } finally { $answer.Close() }
            $m.ToArray()
        }
    }
    catch { & $say ((& $ar '\u0645\u0627 \u0642\u062F\u0631\u062A \u0623\u062C\u064A\u0628 \u0645\u0644\u0641 \u0627\u0644\u0623\u062F\u0627\u0629. \u062A\u0623\u0643\u062F \u0645\u0646 \u0627\u0644\u0646\u062A \u0648\u062C\u0631\u0628 \u0645\u0631\u0629 \u062B\u0627\u0646\u064A\u0629.') + "`n`n" + $_.Exception.Message); return }
    if ([BitConverter]::ToString([Security.Cryptography.SHA256]::Create().ComputeHash($data)).Replace('-', '') -ne '682B463AFAA87553433D751FB166CF29B8437EFFA260D924665EA1491209ED88') { & $say (& $ar '\u0645\u0644\u0641 \u0627\u0644\u0623\u062F\u0627\u0629 \u0645\u0648 \u0627\u0644\u0623\u0635\u0644\u064A\u060C \u0641\u0645\u0627 \u0634\u063A\u0644\u062A\u0647. \u0625\u0630\u0627 \u062A\u0648\u0643 \u0631\u0627\u0641\u0639 \u0646\u0633\u062E\u0629 \u062C\u062F\u064A\u062F\u0629\u060C \u062C\u0631\u0628 \u0628\u0639\u062F \u0639\u0634\u0631 \u062F\u0642\u0627\u064A\u0642.'); return }

    # Gives the opened tool, or nothing when the password is wrong. crypt.ps1 is the other side of this.
    $open = {
        param([string]$Pass, [byte[]]$Data, [string]$Name)
        $key = [Security.Cryptography.Rfc2898DeriveBytes]::new([Text.Encoding]::UTF8.GetBytes($Pass), [Convert]::FromBase64String('2u1idjaLDy4dzwi6C0sNbQ=='), 300000, [Security.Cryptography.HashAlgorithmName]::SHA256).GetBytes(32)
        $part = { param([string]$x) [Security.Cryptography.HMACSHA256]::new([byte[]]$key).ComputeHash([Text.Encoding]::ASCII.GetBytes($x)) }
        $n = $Data.Length - 32; if ($n -lt 32) { return }
        # The name is part of the check, so one tool cannot be put in the place of another
        $tag = [Security.Cryptography.HMACSHA256]::new([byte[]](& $part 'check')).ComputeHash([byte[]]([Text.Encoding]::ASCII.GetBytes($Name) + $Data[0..($n - 1)]))
        if ([Convert]::ToBase64String($tag) -cne [Convert]::ToBase64String($Data, $n, 32)) { return }
        $aes = New-Object Security.Cryptography.AesCryptoServiceProvider; $aes.Key = [byte[]](& $part 'encrypt'); $aes.IV = [byte[]]$Data[0..15]
        [Text.Encoding]::UTF8.GetString($aes.CreateDecryptor().TransformFinalBlock($Data, 16, $n - 16))
    }
    try { [void][Security.Cryptography.Rfc2898DeriveBytes]::new((New-Object byte[] 8), (New-Object byte[] 8), 1, [Security.Cryptography.HashAlgorithmName]::SHA256) }
    catch { & $say (& $ar '\u0648\u064A\u0646\u062F\u0648\u0632 \u0647\u0627\u0644\u062C\u0647\u0627\u0632 \u0642\u062F\u064A\u0645. \u062D\u062F\u0651\u062B\u0647 \u0623\u0648\u0644\u060C \u0648\u0628\u0639\u062F\u0647\u0627 \u0634\u063A\u0651\u0644 \u0627\u0644\u0623\u062F\u0627\u0629.'); return }

    Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase
    $w = [Windows.Markup.XamlReader]::Parse(@'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="yro7e | DS" Width="460" SizeToContent="Height" WindowStartupLocation="CenterScreen" WindowStyle="None" ResizeMode="NoResize" Topmost="True"
        Background="#0B0B0D" Foreground="#F4F4F7" FontFamily="Segoe UI, Tahoma" FontSize="15" FlowDirection="RightToLeft" UseLayoutRounding="True" TextOptions.TextFormattingMode="Display">
  <Window.Resources>
    <LinearGradientBrush x:Key="DFill" StartPoint="0,0" EndPoint="1,1"><GradientStop Color="#FBFBFD" Offset="0"/><GradientStop Color="#CFD0D7" Offset="0.5"/><GradientStop Color="#85868F" Offset="1"/></LinearGradientBrush>
    <LinearGradientBrush x:Key="SFill" StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#FFFFFF" Offset="0"/><GradientStop Color="#F1F1F4" Offset="0.52"/><GradientStop Color="#B9BAC3" Offset="1"/></LinearGradientBrush>
    <Style TargetType="Button">
      <Setter Property="Cursor" Value="Hand"/><Setter Property="Height" Value="42"/><Setter Property="Padding" Value="26,0"/>
      <Setter Property="Background" Value="#0B0B0D"/><Setter Property="Foreground" Value="#F4F4F7"/><Setter Property="BorderBrush" Value="#4A4A53"/><Setter Property="BorderThickness" Value="1"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button">
        <Border x:Name="B" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="4" Padding="{TemplateBinding Padding}">
          <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/></Border>
        <ControlTemplate.Triggers>
          <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="B" Property="Opacity" Value="0.86"/></Trigger>
          <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="B" Property="BorderBrush" Value="#A9B8D6"/><Setter TargetName="B" Property="BorderThickness" Value="2"/></Trigger>
          <Trigger Property="IsEnabled" Value="False"><Setter TargetName="B" Property="Opacity" Value="0.35"/></Trigger>
        </ControlTemplate.Triggers></ControlTemplate></Setter.Value></Setter>
    </Style>
    <Style TargetType="PasswordBox">
      <Setter Property="FlowDirection" Value="LeftToRight"/><Setter Property="FontSize" Value="18"/><Setter Property="Height" Value="44"/><Setter Property="Foreground" Value="#F4F4F7"/><Setter Property="CaretBrush" Value="#F4F4F7"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="PasswordBox">
        <Border x:Name="B" Background="#141418" BorderBrush="#4A4A53" BorderThickness="1" CornerRadius="4"><ScrollViewer x:Name="PART_ContentHost" Margin="10,0" VerticalAlignment="Center"/></Border>
        <ControlTemplate.Triggers><Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="B" Property="BorderBrush" Value="#A9B8D6"/></Trigger></ControlTemplate.Triggers></ControlTemplate></Setter.Value></Setter>
    </Style>
  </Window.Resources>
  <Border x:Name="Frame" BorderBrush="#26262B" BorderThickness="1" Background="#0B0B0D">
    <StackPanel Margin="30,28,30,24">
      <TextBlock x:Name="Head" FontSize="24" FontWeight="Bold" TextWrapping="Wrap"/>
      <TextBlock x:Name="Note" Foreground="#C3C4CC" TextWrapping="Wrap" LineHeight="24" Margin="0,6,0,20"/>
      <TextBlock Text="&#x0643;&#x0644;&#x0645;&#x0629; &#x0627;&#x0644;&#x0633;&#x0631;" Margin="0,0,0,6"/>
      <PasswordBox x:Name="Pass" MaxLength="100" AutomationProperties.Name="&#x0643;&#x0644;&#x0645;&#x0629; &#x0627;&#x0644;&#x0633;&#x0631;"/>
      <StackPanel x:Name="Again" Visibility="Collapsed" Margin="0,16,0,0">
        <TextBlock Text="&#x0627;&#x0643;&#x062A;&#x0628;&#x0647;&#x0627; &#x0645;&#x0631;&#x0629; &#x062B;&#x0627;&#x0646;&#x064A;&#x0629;" Margin="0,0,0,6"/>
        <PasswordBox x:Name="Pass2" MaxLength="100" AutomationProperties.Name="&#x0643;&#x0644;&#x0645;&#x0629; &#x0627;&#x0644;&#x0633;&#x0631; &#x0645;&#x0631;&#x0629; &#x062B;&#x0627;&#x0646;&#x064A;&#x0629;"/>
      </StackPanel>
      <TextBlock x:Name="Msg" TextWrapping="Wrap" MinHeight="24" LineHeight="24" Margin="0,10,0,14"/>
      <Grid>
        <StackPanel Orientation="Horizontal" HorizontalAlignment="Left" VerticalAlignment="Center">
          <Button x:Name="BtnOk" IsDefault="True" Background="#F4F4F7" Foreground="#0B0B0D" FontWeight="SemiBold" BorderThickness="0"/>
          <Button x:Name="BtnCancel" IsCancel="True" Content="&#x0625;&#x0644;&#x063A;&#x0627;&#x0621;" Margin="10,0,0,0"/>
        </StackPanel>
        <StackPanel Orientation="Horizontal" FlowDirection="LeftToRight" HorizontalAlignment="Right" VerticalAlignment="Center">
          <TextBlock Text="yro7e" FontFamily="Segoe Script, Segoe UI" FontSize="24" VerticalAlignment="Center" Margin="0,0,14,0"/>
          <Viewbox Width="56" Height="56"><Canvas Width="1236" Height="1215">
            <Canvas.RenderTransform><TranslateTransform X="-50"/></Canvas.RenderTransform>
            <Path Fill="#F4F4F7" Data="F1 M260 196L236 108C254 128 272 136 290 136C279 100 284 70 303 48C306 75 314 92 326 99C334 92 340 84 343 70C347 86 353 94 362 99C365 75 375 58 388 46C390 26 398 14 410 11C422 14 430 26 432 46C445 58 455 75 458 99C467 94 473 86 477 70C480 84 486 92 494 99C506 92 514 75 517 48C536 70 541 100 530 136C548 136 566 128 584 108L560 196Z"/>
            <Path Fill="{StaticResource DFill}" Data="F0 M68 205H400C560 205 720 255 800 330C890 420 925 560 920 740C910 880 860 990 790 1050C700 1125 580 1150 450 1150H68C120 1120 148 1062 148 962V396C148 300 120 238 68 205ZM400 262C366 272 350 300 350 350V1004C350 1060 368 1086 400 1094C600 1090 715 920 715 660C715 420 600 262 400 262Z"/>
            <Path Stroke="#0B0B0D" Fill="#0B0B0D" StrokeThickness="52" StrokeLineJoin="Round" Data="F1 M1216 234L1242 450L1222 452C1190 340 1120 266 1020 266C940 266 895 340 893 420C900 520 970 560 1090 635C1200 705 1268 800 1270 930C1270 1090 1150 1200 965 1200C890 1200 820 1185 768 1165L751 1076L800 1040C850 1110 910 1150 985 1150C1070 1150 1121 1080 1121 970C1118 890 1040 830 935 768C820 700 752 610 750 480C752 330 860 216 1030 216C1100 216 1160 225 1216 234Z"/>
            <Path Fill="{StaticResource SFill}" Data="F1 M1216 234L1242 450L1222 452C1190 340 1120 266 1020 266C940 266 895 340 893 420C900 520 970 560 1090 635C1200 705 1268 800 1270 930C1270 1090 1150 1200 965 1200C890 1200 820 1185 768 1165L751 1076L800 1040C850 1110 910 1150 985 1150C1070 1150 1121 1080 1121 970C1118 890 1040 830 935 768C820 700 752 610 750 480C752 330 860 216 1030 216C1100 216 1160 225 1216 234Z"/>
          </Canvas></Viewbox>
        </StackPanel>
      </Grid>
    </StackPanel>
  </Border>
</Window>
'@)
    $u = @{ Code = $null }; foreach ($n in 'Head', 'Note', 'Pass', 'Msg', 'BtnOk', 'BtnCancel', 'Frame') { $u[$n] = $w.FindName($n) }
    $u.Head.Text = & $ar '\u0623\u062F\u0627\u0629 \u0627\u0644\u062D\u0645\u0627\u064A\u0629'; $u.Note.Text = & $ar '\u0647\u0627\u0644\u0623\u062F\u0627\u0629 \u062E\u0627\u0635\u0629. \u0627\u0643\u062A\u0628 \u0643\u0644\u0645\u0629 \u0627\u0644\u0633\u0631 \u0639\u0634\u0627\u0646 \u062A\u0641\u062A\u062D.'; $u.BtnOk.Content = & $ar '\u0627\u0641\u062A\u062D'
    $msg = { param([string]$x, [string]$c = '#C3C4CC') $u.Msg.Text = $x; $u.Msg.Foreground = $c }
    $u.Pass.add_PasswordChanged({ & $msg $(if ($u.Pass.Password -match '[^\x20-\x7E]') { & $ar '\u0627\u0644\u0643\u064A\u0628\u0648\u0631\u062F \u0639\u0631\u0628\u064A. \u062D\u0648\u0651\u0644\u0647 \u0625\u0646\u062C\u0644\u064A\u0632\u064A \u0628\u0632\u0631 Alt \u0645\u0639 Shift.' } else { '' }) '#E8B85A' })
    $u.BtnOk.add_Click({
            if (-not $u.Pass.Password) { return }
            & $msg (& $ar '\u0644\u062D\u0638\u0629...'); $u.BtnOk.IsEnabled = $false; $w.Dispatcher.Invoke([Action] { }, [Windows.Threading.DispatcherPriority]::Background)
            $u.Code = & $open $u.Pass.Password $data $name
            if ($u.Code) { $w.Close(); return }
            $u.Pass.Clear(); & $msg (& $ar '\u0643\u0644\u0645\u0629 \u0627\u0644\u0633\u0631 \u063A\u0644\u0637. \u062C\u0631\u0628 \u0645\u0631\u0629 \u062B\u0627\u0646\u064A\u0629.') '#F0716B'; $u.BtnOk.IsEnabled = $true; [void]$u.Pass.Focus()
        })
    $u.Frame.add_MouseLeftButtonDown({ $w.DragMove() })
    $w.add_ContentRendered({ [void]$w.Activate(); [void]$u.Pass.Focus() })
    [void]$w.ShowDialog()
    $u.Code
}
if ($DSCode) { & ([scriptblock]::Create($DSCode)) }
