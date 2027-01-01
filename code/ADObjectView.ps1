<#
.SYNOPSIS

    ADObjectView is a PowerShell tool for inventory the Active directory objects, such as :
    (users, groups, computers and group policies). It's very important to know how many objects are in your domain controller.

.DESCRIPTION

    This tool simplifies the management of Active Directory objects, just in one click:

    - Know how many users, groups, computers and GPO objects you have.
    - Know disabled, expired, locked, inactive and dormant accounts
    - Know users whom have sIDHistory, Admincount equal 1 and Service Principal Names, aka SPNs.
    - Know how many security groups exist and Empty groups
    - Know how many users are members of critical security groups, such as (Administrators, DA and EA)
    - Know how many group policy objects exist and where linked
    - Know deleted Objects.

.HOW TO USE IT

    Run only the script, and manage all with GUI

.EXAMPLE

    .\ADObjectView.ps1 

.NOTES

    Author: Marlyns NKUNGA
    Version: 1.0.0
    Date: 12/2026
#>

Try {
    $checkEnv = Get-ADDomainController
    if ($checkEnv.IsGlobalCatalog -eq $true){

        # Domain and Groups SID
        $DNSid = (Get-ADDomain).DomainSid.Value
        $DASid = (Get-ADGroup -Filter "SID -eq ""$DNSid-512""").SID.Value
        $EASid = (Get-ADGroup -Filter "SID -eq ""$DNSid-519""").SID.Value
        $AdmSid = (Get-ADGroup -Filter "SID -eq ""S-1-5-32-544""").SID.Value
    }
    else {
         [System.Windows.MessageBox]::Show("This tool can be run only on the domain controller.", "Warning", "OK", "Warning")
         Break;
        }
}
catch
{
    [System.Windows.MessageBox]::Show("This tool can be run only on the domain controller.", "Warning", "OK", "Warning")
}

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase
function Get-Refress {

    function Get-DN 
        {
            $DN = (Get-ADDomainController)
            $lblDomainName.Text = if ($DN.Domain) { $DN.Domain } else { "N/A" }
        }

    function Get-CountUser
        {
            $totalCount = @(Get-ADUser -Filter *).Count
            $txtTotalCount.Text = if ($totalCount -ne "0"){$totalCount} else {"0"}
        }

    function Get-CountDisabledUser
        {
            $totalCount = @(Get-ADUser -Filter 'Enabled -eq $false -AND Name -ne "Guest" -AND Name -ne "krbtgt"').Count
            $txtDisabled.Text = if ($totalCount -ne "0"){$totalCount} else {"0"}
        }

    function Get-CountInactiveUser
        {
            #Inactive last 90 days or 3 Months
            $when = [DateTime]::Today.AddDays(-90)
            $totalCount = @(Get-ADUser -Filter '(LastLogonTimestamp -lt $when) -AND (Name -ne "krbtgt" -AND Name -ne "Guest") -AND (Enabled -eq $true)' `
                                       -Properties * | Select-Object Name,PasswordLastSet,@{N="LastLogonTimestamp";E={[datetime]::FromFileTime($_.LastLogonTimestamp)}}).Count
            $txtInactiveUser.Text = if ($totalCount -ne "0"){$totalCount} else {"0"}
        }

    function Get-CountDormantAccount
        {
            # Dormant Account last 270 days or 9 Months
            $when = [DateTime]::Today.AddDays(-270)
            $totalCount = @(Get-ADUser -Filter '(LastLogonTimestamp -lt $when) -AND (Name -ne "krbtgt" -AND Name -ne "Guest") -AND (Enabled -eq $true)' `
                          -Properties * | Select-Object Name,PasswordLastSet,@{N="LastLogonTimestamp";E={[datetime]::FromFileTime($_.LastLogonTimestamp)}}).Count
            $txtDormant.Text = if ($totalCount) { $totalCount } else { "0" }
        }

    function Get-CountExpiredUser
        {
            $totalCount = @(Search-ADAccount -UsersOnly -AccountExpired).Count
            $txtExpiredUser.Text = if ($totalCount -ne "0"){$totalCount} else {"0"}
        }

    function Get-AdminCount 
        {
            $totalCount = @(Get-ADUser -Filter 'AdminCount -eq "1" -AND Name -ne "krbtgt"').Count
            $txtadmincount.Text = if ($totalCount -ne "0"){$totalCount} else {"0"}
        }

    function Get-CountLockedUser 
        {
            $totalCount = @(Get-ADUser -Filter * -Properties LockedOut | Where LockedOut -EQ $true | Select-Object Name).Count
            $txtLockedUser.Text = if ($totalCount -ne "0"){$totalCount} else {"0"}
        }

    function Get-CountUsersIDHistory
        {
            $totalCount = @(Get-ADUser -Filter * -Properties SIDHistory | Where-Object {$_.SIDHistory -ne $null}).Count
            $txtsIDHistory.Text = if ($totalCount -ne "0"){$totalCount} else {"0"}
        }

    function Get-CountUserSPN
        {
            $totalCount = @(Get-ADUser -Filter {(servicePrincipalName -like "*") -AND (Name -ne "krbtgt")} -Properties servicePrincipalName).Count
            $txtSPNs.Text = if ($totalCount -ne "0"){$totalCount} else {"0"}
        }

    function Get-CountGroup
        {
            $totalCount = @(Get-ADGroup -Filter *).Count
            $txtTotalGroup.Text = if ($totalCount -ne "0"){$totalCount} else {"0"}
        }
    
    function Get-CountEmptyGroup
        {
            $totalCount = @(Get-ADGroup -Filter {Members -notlike "*"}).Count
            $txtEmptyGroup.Text = if ($totalCount -ne "0"){$totalCount} else {"0"}
        }

    function Get-CountPrivGroup
        {
            $totalCount = @(Get-ADGroup -Filter {AdminCount -eq "1"}).Count
            $txtPrivGroup.Text = if ($totalCount -ne "0"){$totalCount} else {"0"}
        }

    function Get-CountAdmMember
        {
            $totalCount = @(Get-ADGroupMember -Identity $AdmSid).Count
            $txtAdmins.Text = if ($totalCount -ne "0"){$totalCount} else {"0"}
        }

    function Get-CountDAMember
        {
            $totalCount = @(Get-ADGroupMember -Identity $DASid).Count
            $txtDA.Text = if ($totalCount -ne "0"){$totalCount} else {"0"}
        }

    function Get-CountEAMember
        {
            $totalCount = @(Get-ADGroupMember -Identity $EASid).Count
            $txtEA.Text = if ($totalCount -ne "0"){$totalCount} else {"0"}
        }

    function Get-CountComputer
        {
            $totalCount = @(Get-ADComputer -Filter *).Count
            $txtComputer.Text = if ($totalCount -ne "0"){$totalCount} else {"0"}
        }

    function Get-CountDController
        {
            $totalCount = @(Get-ADDomainController -Filter *).count
            $txtDC.Text = if ($totalCount -ne "0"){$totalCount} else {"0"}
        }

    function Get-CountDisabledComputer
        {
            $totalCount = @(Get-ADComputer -Filter {Enabled -eq $false}).Count
            $txtDisabledComputer.Text = if ($totalCount -ne "0"){$totalCount} else {"0"}
        }

    function Get-CountInactiveComputer
        {
            $totalCount = @(Search-ADAccount -ComputersOnly -AccountInactive).count
            $txtInactiveComputer.Text = if ($totalCount -ne "0"){$totalCount} else {"0"}
        }   

    function Get-CountGPO 
        {
            $totalcount = @(Get-GPO -All).count
            $txtGPO.Text = if ($totalCount -ne "0"){$totalCount} else {"0"}
        }

    function Get-CountDeletedObjects 
        {
            $totalCount = @(Get-ADObject -IncludeDeletedObjects -filter {isdeleted -eq $true }).Count
            $txtDeletedObj.Text = if ($totalCount -ne "0"){$totalCount} else {"0"}
        }
   
    Get-DN
    Get-CountUser
    Get-CountDisabledUser
    Get-CountInactiveUser
    Get-CountDormantAccount
    Get-CountExpiredUser
    Get-AdminCount
    Get-CountLockedUser
    Get-CountUsersIDHistory
    Get-CountUserSPN
    Get-CountGroup
    Get-CountAdmMember
    Get-CountDAMember
    Get-CountEAMember
    Get-CountEmptyGroup
    Get-CountPrivGroup
    Get-CountComputer
    Get-CountDController
    Get-CountInactiveComputer
    Get-CountDisabledComputer
    Get-CountGPO
    Get-CountDeletedObjects
}

# txtsearch scopes

$userData = Get-ADUser -Filter * -Properties * |
            Select-Object Name, SamAccountName, Enabled, Mail, Department, SmartcardLogonRequired, AccountNotDelegated, CannotChangePassword, PasswordNeverExpires, PasswordLastSet, LastLogonDate, DistinguishedName, SID, whenCreated |
            Sort-Object -Property Name
$userCollection = [System.Collections.ArrayList]@($userData)

$computerData = Get-ADComputer -Filter * -Properties * | Select-Object Name, DNSHostName, Enabled, IPv4Address, isCriticalSystemObject, LastLogonDate, OperatingSystem, @{Name = 'KerberosEncryptionType';Expression = {($_.KerberosEncryptionType) -join ';' }}, SID, DistinguishedName, WhenChanged, whenCreated | Sort-Object -Property Name
$computerCollection = [System.Collections.ArrayList]@($computerData)

$groupData = Get-ADGroup -Filter * -Properties * | Select-Object Name, SamAccountName, isCriticalSystemObject, GroupCategory, GroupScope, DistinguishedName, SID, whenCreated | Sort-Object Name
$groupCollection = [System.Collections.ArrayList]@($groupData)

$AllGpos = Get-GPO -All
$gpoData = foreach ($Gid in $AllGpos) {
    [xml]$Gpo = Get-GPOReport -ReportType Xml -Guid $Gid.Id
    [PSCustomObject]@{
        "Name" = $Gpo.GPO.Name
        "Id" = $Gpo.GPO.Identifier.Identifier.'#text'
        "Domain" = $Gpo.GPO.Identifier.Domain.'#text'
        "Computer Enabled" = $Gpo.GPO.Computer.Enabled
        "User Enabled" = $Gpo.GPO.User.Enabled
        "LinkEnforced" = $Gpo.GPO.LinksTo.NoOverride
        "LinkEnabled" = $Gpo.GPO.LinksTo.Enabled
        "LinkPath" = $Gpo.GPO.LinksTo.SOMPath
        "RealTime" = $Gpo.GPO.ReadTime
        "ModificationTime" = $Gpo.GPO.ModifiedTime
        "CreationTime" = $Gpo.GPO.CreatedTime
    }
}

$gpoCollection = [System.Collections.ArrayList]@($gpoData)

$objData = Get-ADObject -IncludeDeletedObjects -filter {isdeleted -eq $true} | Select Name, Deleted, objectClass, ObjectGUID, DistinguishedName | Sort-Object -Property Name
$objCollection = [System.Collections.ArrayList]@($objData)

# xaml codes
[xml]$xaml = @"
<Window 
        xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="AD Object View" Height="450" Width="800" WindowStartupLocation="CenterScreen" Background="#555555" SizeToContent="WidthAndHeight">
    <Grid Margin="5">
        <!-- Grid.ColumnDefinitions -->
            <!-- ColumnDefinition Width="*"/ -->
        <!-- /Grid.ColumnDefinitions -->

        <!-- Main Dashboard Content Area (Column 1) -->
        <Grid Grid.Column="1">
            <Grid.RowDefinitions>
                <RowDefinition Height="Auto"/>
                <RowDefinition Height="Auto"/> <RowDefinition Height="Auto"/>
                <RowDefinition Height="Auto"/>
                <RowDefinition Height="Auto"/>
                <RowDefinition Height="Auto"/>
                <RowDefinition Height="*"/>
            </Grid.RowDefinitions>

            <Border Grid.Column="0" x:Name="TopColumn" Background="#f5f5f5" CornerRadius="6" Margin="0,0,0,0" Padding="15" HorizontalAlignment="Stretch" BorderThickness="1" BorderBrush="Black">
                <StackPanel Grid.Row="0" Orientation="Horizontal" Margin="0,0,0,0">
                    <TextBlock Grid.Row="0" Grid.Column="0" Name="domain" Text="Domain Name : " FontWeight="Bold" Margin="0,4"  Foreground="Black" />
                    <TextBlock Grid.Row="0" Grid.Column="1" Name="lblDomainName" Text="-" Margin="0,4" TextWrapping="Wrap"  Foreground="Black"/>
                </StackPanel>
            </Border>
            <StackPanel Grid.Row="0" Orientation="Horizontal" HorizontalAlignment="Right" Margin="0,0,0,0">
                <TextBlock Grid.Row="0" Grid.Column="2" x:Name="separator" Text="|" Foreground="Black" FontSize="13" Height="40" VerticalAlignment="Bottom" HorizontalAlignment="Center" Margin="0,0,10,0"/>
                <Button Grid.Row="0" Grid.Column="2" Content="Refresh" x:Name="btnRefresh" Height="18" Background="#f5f5f5" Foreground="Black" BorderThickness="0" Margin="0,0,10,0" Cursor="Hand"/>
                <Button Grid.Row="0" Grid.Column="2" Content="Dark Mode" x:Name="btnDarkMode" Height="18" Background="#f5f5f5" Foreground="Black" BorderThickness="0" Margin="0,0,10,0" Cursor="Hand"/>
                <Button Grid.Row="0" Grid.Column="2" Content="Export" x:Name="btnExport" Height="18" Background="#f5f5f5" Foreground="Black" BorderThickness="0" Margin="0,0,10,0" Cursor="Hand"/>
                <Button Grid.Row="0" Grid.Column="2" Content="About" x:Name="btnAbout" Height="18" Background="#f5f5f5" Foreground="Black" BorderThickness="0" Margin="0,0,20,0" Cursor="Hand"/>
            </StackPanel>

            <!-- Top Controls: Search & Export Button -->
            <StackPanel Orientation="Horizontal" HorizontalAlignment="Center">
                <TextBlock Name="search" Text="Search" VerticalAlignment="Center" Margin="0,0,10,0" FontFamily="Segoe UI" Foreground="Black" FontSize="12"/>
                <TextBox Name="txtSearch" Width="300" Height="25" VerticalContentAlignment="Center" Margin="0,0,40,0" HorizontalAlignment="Center" Background="#f5f5f5" Foreground="Black" BorderThickness="1" BorderBrush="Black"/>
            </StackPanel>

            <!-- Stat Cards Grid -->
            <Grid Grid.Row="1" Margin="0,5,0,5">
                <Grid.ColumnDefinitions>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="*"/>
                </Grid.ColumnDefinitions>

                <!-- Card 1 -->
                <Border Grid.Column="0" Name="Column0" Background="#f5f5f5" CornerRadius="6" Margin="0,0,0,0" Padding="15">
                    <StackPanel>
                        <TextBlock Name="txtblk0" Text="Total Users" Foreground="Black" FontSize="12"/>
                        <TextBlock x:Name="txtTotalCount" Text="N/A" Foreground="Black" FontSize="26" FontWeight="Bold"/>
                        <Button Name="btnview0" Content="view all" Width="40" Height="30" Background="#f5f5f5" Foreground="Black" BorderThickness="0" Cursor="Hand" FontFamily="Segoe UI" HorizontalAlignment="left" FontSize="12"/>
                    </StackPanel>
                </Border>

                <!-- Card 2 -->
                <Border Grid.Column="1" Name="Column1" Background="#f5f5f5" CornerRadius="6" Margin="5,0,0,0" Padding="15">
                    <StackPanel>
                        <TextBlock Name="txtblk1" Text="Disabled Users" Foreground="Black" FontSize="12"/>
                        <TextBlock x:Name="txtDisabled" Text="N/A" Foreground="Black" FontSize="26" FontWeight="Bold"/>
                        <Button Name="btnview1" Content="view all" Width="40" Height="30" Background="#f5f5f5" Foreground="Black" BorderThickness="0" Cursor="Hand" FontFamily="Segoe UI" HorizontalAlignment="left" FontSize="12"/>
                    </StackPanel>
                </Border>

                <Border Grid.Column="2" Name="Column2" Background="#f5f5f5" CornerRadius="6" Margin="5,0,0,0" Padding="15">
                    <StackPanel>
                        <TextBlock Name="txtblk2" Text="Inactive Users" Foreground="Black" FontSize="12"/>
                        <TextBlock x:Name="txtInactiveUser" Text="N/A" Foreground="Black" FontSize="26" FontWeight="Bold"/>
                        <Button Name="btnview2" Content="view all" Width="40" Height="30" Background="#f5f5f5" Foreground="Black" BorderThickness="0" Cursor="Hand" FontFamily="Segoe UI" HorizontalAlignment="left" FontSize="12"/>
                    </StackPanel>
                </Border>

                <Border Grid.Column="3" Name="Column3" Background="#f5f5f5" CornerRadius="6" Margin="5,0,0,0" Padding="15">
                    <StackPanel>
                        <TextBlock Name="txtblk3" Text="Dormant Accounts" Foreground="Black" FontSize="12"/>
                        <TextBlock x:Name="txtDormant" Text="N/A" Foreground="Black" FontSize="26" FontWeight="Bold"/>
                        <Button Name="btnview3" Content="view all" Width="40" Height="30" Background="#f5f5f5" Foreground="Black" BorderThickness="0" Cursor="Hand" FontFamily="Segoe UI" HorizontalAlignment="left" FontSize="12"/>
                    </StackPanel>
                </Border>

                <Border Grid.Column="4" Name="Column4" Background="#f5f5f5" CornerRadius="6" Margin="5,0,0,0" Padding="15">
                    <StackPanel>
                        <TextBlock Name="txtblk4" Text="Expired Users" Foreground="Black" FontSize="12"/>
                        <TextBlock x:Name="txtExpiredUser" Text="N/A" Foreground="Black" FontSize="26" FontWeight="Bold"/>
                        <Button Name="btnview4" Content="view all" Width="40" Height="30" Background="#f5f5f5" Foreground="Black" BorderThickness="0" Cursor="Hand" FontFamily="Segoe UI" HorizontalAlignment="left" FontSize="12"/>
                    </StackPanel>
                </Border>

                <Border Grid.Column="5" Name="Column5" Background="#f5f5f5" CornerRadius="6" Margin="5,0,0,0" Padding="15">
                    <StackPanel>
                        <TextBlock Name="txtblk5" Text="Locked Users" Foreground="Black" FontSize="12"/>
                        <TextBlock x:Name="txtLockedUser" Text="N/A" Foreground="Black" FontSize="26" FontWeight="Bold"/>
                        <Button Name="btnview5" Content="view all" Width="40" Height="30" Background="#f5f5f5" Foreground="Black" BorderThickness="0" Cursor="Hand" FontFamily="Segoe UI" HorizontalAlignment="left" FontSize="12"/>
                    </StackPanel>
                </Border>

                <Border Grid.Column="6" Name="Column6" Background="#f5f5f5" CornerRadius="6" Margin="5,0,0,0" Padding="15">
                    <StackPanel>
                        <TextBlock Name="txtblk6" Text="Users with AdminCount 1" Foreground="Black" FontSize="12"/>
                        <TextBlock x:Name="txtAdminCount" Text="N/A" Foreground="Black" FontSize="26" FontWeight="Bold"/>
                        <Button Name="btnview6" Content="view all" Width="40" Height="30" Background="#f5f5f5" Foreground="Black" BorderThickness="0" Cursor="Hand" FontFamily="Segoe UI" HorizontalAlignment="left" FontSize="12"/>
                    </StackPanel>
                </Border>
            </Grid>

            <!-- Stat Cards Grid -->
            <Grid Grid.Row="2" Margin="0,0,0,5">
                <Grid.ColumnDefinitions>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="*"/>
                </Grid.ColumnDefinitions>

                <!-- Card 1 -->
                <Border Grid.Column="0" Name="Column7" Background="#f5f5f5" CornerRadius="6" Margin="0,0,0,0" Padding="15">
                    <StackPanel>
                        <TextBlock Name="txtblk7" Text="Users with sIDHistory" Foreground="Black" FontSize="12"/>
                        <TextBlock x:Name="txtsIDHistory" Text="N/A" Foreground="Black" FontSize="26" FontWeight="Bold"/>
                        <Button Name="btnview7" Content="view all" Width="40" Height="30" Background="#f5f5f5" Foreground="Black" BorderThickness="0" Cursor="Hand" FontFamily="Segoe UI" HorizontalAlignment="left" FontSize="12"/>
                    </StackPanel>
                </Border>

                <!-- Card 2 -->
                <Border Grid.Column="1" Name="Column8" Background="#f5f5f5" CornerRadius="6" Margin="5,0,0,0" Padding="15">
                    <StackPanel>
                        <TextBlock Name="txtblk8" Text="Users with SPNs" Foreground="Black" FontSize="12"/>
                        <TextBlock x:Name="txtSPNs" Text="N/A" Foreground="Black" FontSize="26" FontWeight="Bold"/>
                        <Button Name="btnview8" Content="view all" Width="40" Height="30" Background="#f5f5f5" Foreground="Black" BorderThickness="0" Cursor="Hand" FontFamily="Segoe UI" HorizontalAlignment="left" FontSize="12"/>
                    </StackPanel>
                </Border>

                <Border Grid.Column="2" Name="Column9" Background="#f5f5f5" CornerRadius="6" Margin="5,0,0,0" Padding="15">
                    <StackPanel>
                        <TextBlock Name="txtblk9" Text="Total Groups" Foreground="Black" FontSize="12"/>
                        <TextBlock x:Name="txtTotalGroup" Text="N/A" Foreground="Black" FontSize="26" FontWeight="Bold"/>
                        <Button Name="btnview9" Content="view all" Width="40" Height="30" Background="#f5f5f5" Foreground="Black" BorderThickness="0" Cursor="Hand" FontFamily="Segoe UI" HorizontalAlignment="left" FontSize="12"/>
                    </StackPanel>
                </Border>

                <Border Grid.Column="3" Name="Column10" Background="#f5f5f5" CornerRadius="6" Margin="5,0,0,0" Padding="15">
                    <StackPanel>
                        <TextBlock Name="txtblk10" Text="Member of the Administrators" Foreground="Black" FontSize="12"/>
                        <TextBlock x:Name="txtAdmins" Text="N/A" Foreground="Black" FontSize="26" FontWeight="Bold"/>
                        <Button Name="btnview10" Content="view all" Width="40" Height="30" Background="#f5f5f5" Foreground="Black" BorderThickness="0" Cursor="Hand" FontFamily="Segoe UI" HorizontalAlignment="left" FontSize="12"/>
                    </StackPanel>
                </Border>

                <Border Grid.Column="4" Name="Column11" Background="#f5f5f5" CornerRadius="6" Margin="5,0,0,0" Padding="15">
                    <StackPanel>
                        <TextBlock Name="txtblk11" Text="Member of the Domain Admins" Foreground="Black" FontSize="12"/>
                        <TextBlock x:Name="txtDA" Text="N/A" Foreground="Black" FontSize="26" FontWeight="Bold"/>
                        <Button Name="btnview11" Content="view all" Width="40" Height="30" Background="#f5f5f5" Foreground="Black" BorderThickness="0" Cursor="Hand" FontFamily="Segoe UI" HorizontalAlignment="left" FontSize="12"/>
                    </StackPanel>
                </Border>

                <Border Grid.Column="5" Name="Column12" Background="#f5f5f5" CornerRadius="6" Margin="5,0,0,0" Padding="15">
                    <StackPanel>
                        <TextBlock Name="txtblk12" Text="Member of the Enterprise Admins" Foreground="Black" FontSize="12"/>
                        <TextBlock x:Name="txtEA" Text="N/A" Foreground="Black" FontSize="26" FontWeight="Bold"/>
                        <Button Name="btnview12" Content="view all" Width="40" Height="30" Background="#f5f5f5" Foreground="Black" BorderThickness="0" Cursor="Hand" FontFamily="Segoe UI" HorizontalAlignment="left" FontSize="12"/>
                    </StackPanel>
                </Border>

                <Border Grid.Column="6" Name="Column13" Background="#f5f5f5" CornerRadius="6" Margin="5,0,0,0" Padding="15">
                    <StackPanel>
                        <TextBlock Name="txtblk13" Text="Privileged Groups" Foreground="Black" FontSize="12"/>
                        <TextBlock x:Name="txtPrivGroup" Text="N/A" Foreground="Black" FontSize="26" FontWeight="Bold"/>
                        <Button Name="btnview13" Content="view all" Width="40" Height="30" Background="#f5f5f5" Foreground="Black" BorderThickness="0" Cursor="Hand" FontFamily="Segoe UI" HorizontalAlignment="left" FontSize="12"/>
                    </StackPanel>
                </Border>
            </Grid>

            <!-- Stat Cards Grid -->
            <Grid Grid.Row="3" Margin="0,0,0,5">
                <Grid.ColumnDefinitions>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="*"/>
                </Grid.ColumnDefinitions>

                <!-- Card 1 -->
                <Border Grid.Column="0" Name="Column14" Background="#f5f5f5" CornerRadius="6" Margin="0,0,0,0" Padding="15">
                    <StackPanel>
                        <TextBlock Name="txtblk14" Text="Empty Groups" Foreground="Black" FontSize="12"/>
                        <TextBlock x:Name="txtEmptyGroup" Text="N/A" Foreground="Black" FontSize="26" FontWeight="Bold"/>
                        <Button Name="btnview14" Content="view all" Width="40" Height="30" Background="#f5f5f5" Foreground="Black" BorderThickness="0" Cursor="Hand" FontFamily="Segoe UI" HorizontalAlignment="left" FontSize="12"/>
                    </StackPanel>
                </Border>

                <!-- Card 2 -->
                <Border Grid.Column="1" Name="Column15" Background="#f5f5f5" CornerRadius="6" Margin="5,0,0,0" Padding="15">
                    <StackPanel>
                        <TextBlock Name="txtblk15" Text="Total Computers" Foreground="Black" FontSize="12"/>
                        <TextBlock x:Name="txtComputer" Text="N/A" Foreground="Black" FontSize="26" FontWeight="Bold"/>
                        <Button Name="btnview15" Content="view all" Width="40" Height="30" Background="#f5f5f5" Foreground="Black" BorderThickness="0" Cursor="Hand" FontFamily="Segoe UI" HorizontalAlignment="left" FontSize="12"/>
                    </StackPanel>
                </Border>

                <Border Grid.Column="2" Name="Column16" Background="#f5f5f5" CornerRadius="6" Margin="5,0,0,0" Padding="15">
                    <StackPanel>
                        <TextBlock Name="txtblk16" Text="Domain Controllers" Foreground="Black" FontSize="12"/>
                        <TextBlock x:Name="txtDC" Text="N/A" Foreground="Black" FontSize="26" FontWeight="Bold"/>
                        <Button Name="btnview16" Content="view all" Width="40" Height="30" Background="#f5f5f5" Foreground="Black" BorderThickness="0" Cursor="Hand" FontFamily="Segoe UI" HorizontalAlignment="left" FontSize="12"/>
                    </StackPanel>
                </Border>

                <Border Grid.Column="3" Name="Column17" Background="#f5f5f5" CornerRadius="6" Margin="5,0,0,0" Padding="15">
                    <StackPanel>
                        <TextBlock Name="txtblk17" Text="Inactive Computers" Foreground="Black" FontSize="12"/>
                        <TextBlock x:Name="txtInactiveComputer" Text="N/A" Foreground="Black" FontSize="26" FontWeight="Bold"/>
                        <Button Name="btnview17" Content="view all" Width="40" Height="30" Background="#f5f5f5" Foreground="Black" BorderThickness="0" Cursor="Hand" FontFamily="Segoe UI" HorizontalAlignment="left" FontSize="12"/>
                    </StackPanel>
                </Border>

                <Border Grid.Column="4" Name="Column18" Background="#f5f5f5" CornerRadius="6" Margin="5,0,0,0" Padding="15">
                    <StackPanel>
                        <TextBlock Name="txtblk18" Text="Disabled Computers" Foreground="Black" FontSize="12"/>
                        <TextBlock x:Name="txtDisabledComputer" Text="N/A" Foreground="Black" FontSize="26" FontWeight="Bold"/>
                        <Button Name="btnview18" Content="view all" Width="40" Height="30" Background="#f5f5f5" Foreground="Black" BorderThickness="0" Cursor="Hand" FontFamily="Segoe UI" HorizontalAlignment="left" FontSize="12"/>
                    </StackPanel>
                </Border>

                <Border Grid.Column="5" Name="Column19" Background="#f5f5f5" CornerRadius="6" Margin="5,0,0,0" Padding="15">
                    <StackPanel>
                        <TextBlock Name="txtblk19" Text="Total GPOs" Foreground="Black" FontSize="12"/>
                        <TextBlock x:Name="txtGpo" Text="N/A" Foreground="Black" FontSize="26" FontWeight="Bold"/>
                        <Button Name="btnview19" Content="view all" Width="40" Height="30" Background="#f5f5f5" Foreground="Black" BorderThickness="0" Cursor="Hand" FontFamily="Segoe UI" HorizontalAlignment="left" FontSize="12"/>
                    </StackPanel>
                </Border>

                <Border Grid.Column="6" Name="Column20" Background="#f5f5f5" CornerRadius="6" Margin="5,0,0,0" Padding="15">
                    <StackPanel>
                        <TextBlock Name="txtblk20" Text="Deleted Objects" Foreground="Black" FontSize="12"/>
                        <TextBlock x:Name="txtDeletedObj" Text="N/A" Foreground="Black" FontSize="26" FontWeight="Bold"/>
                        <Button Name="btnview20" Content="view all" Width="40" Height="30" Background="#f5f5f5" Foreground="Black" BorderThickness="0" Cursor="Hand" FontFamily="Segoe UI" HorizontalAlignment="left" FontSize="12"/>
                    </StackPanel>
                </Border>
            </Grid>

            <!-- DataGrid -->
            <Grid Grid.Row="6" Margin="0,0,0,0">
                <DataGrid Name="DataGrid" AutoGenerateColumns="True" IsReadOnly="True" AlternatingRowBackground="#a9a9a9" GridLinesVisibility="Horizontal" Margin="0,0,0,0"/>
            </Grid>
        </Grid>
    </Grid>
</Window>
"@

# Clean up XAML & Load Window
$reader = New-Object System.Xml.XmlNodeReader($xaml)
$xamlForm = [System.Windows.Markup.XamlReader]::Load($reader)

$xaml.SelectNodes("//*[@*[name()='x:Name' or name()='Name']]") | ForEach-Object {
    $controlName = $_.Name
    if (-not $controlName) { $controlName = $_.Attributes['x:Name'].Value }
    Set-Variable -Name $controlName -Value $xamlForm.FindName($controlName) -Scope Script
}

# Dark Mode Codes
$brushConverter = New-Object System.Windows.Media.BrushConverter
$script:isDark = $false
$btnDarkMode.Add_Click({
    if (-not $script:isDark) {
        $xamlForm.Background = $brushConverter.ConvertFromString("#555555")
        $btnExport.Background = $brushConverter.ConvertFromString("#252525")
        $btnDarkMode.Background = $brushConverter.ConvertFromString("#252525")
        $TopColumn.Background = $brushConverter.ConvertFromString("#252525")
        $btnRefresh.Background = $brushConverter.ConvertFromString("#252525")
        $btnAbout.Background = $brushConverter.ConvertFromString("#252525")
        $DataGrid.Background = $brushConverter.ConvertFromString("#252525")
        $txtSearch.Background = $brushConverter.ConvertFromString("#252525")
        $search.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $btnRefresh.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $btnExport.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $btnAbout.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $btnDarkMode.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $domain.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $lblDomainName.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $separator.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtSearch.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtSearch.BorderBrush = $brushConverter.ConvertFromString("#ffffff")
        $txtblk0.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtTotalCount.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $btnview0.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtblk1.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtDisabled.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $btnview1.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtblk2.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtInactiveUser.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $btnview2.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtblk3.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtDormant.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $btnview3.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtblk4.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtExpiredUser.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $btnview4.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtblk5.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtLockedUser.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $btnview5.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtblk6.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtAdminCount.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $btnview6.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtblk7.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtsIDHistory.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $btnview7.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtblk8.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtSPNs.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $btnview8.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtblk9.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtTotalGroup.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $btnview9.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtblk10.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtAdmins.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $btnview10.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtblk11.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtDA.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $btnview11.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtblk12.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtEA.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $btnview12.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtblk13.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtPrivGroup.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $btnview13.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtblk14.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtEmptyGroup.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $btnview14.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtblk15.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtComputer.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $btnview15.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtblk16.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtDC.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $btnview16.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtblk17.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtInactiveComputer.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $btnview17.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtblk18.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtDisabledComputer.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $btnview18.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtblk19.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtGpo.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $btnview19.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtblk20.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $txtDeletedObj.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $btnview20.Foreground = $brushConverter.ConvertFromString("#ffffff")
        $Column0.Background = $brushConverter.ConvertFromString("#252525")
        $Column1.Background = $brushConverter.ConvertFromString("#252525")
        $Column2.Background = $brushConverter.ConvertFromString("#252525")
        $Column3.Background = $brushConverter.ConvertFromString("#252525")
        $Column4.Background = $brushConverter.ConvertFromString("#252525")
        $Column5.Background = $brushConverter.ConvertFromString("#252525")
        $Column6.Background = $brushConverter.ConvertFromString("#252525")
        $Column7.Background = $brushConverter.ConvertFromString("#252525")
        $Column8.Background = $brushConverter.ConvertFromString("#252525")
        $Column9.Background = $brushConverter.ConvertFromString("#252525")
        $Column10.Background = $brushConverter.ConvertFromString("#252525")
        $Column11.Background = $brushConverter.ConvertFromString("#252525")
        $Column12.Background = $brushConverter.ConvertFromString("#252525")
        $Column13.Background = $brushConverter.ConvertFromString("#252525")
        $Column14.Background = $brushConverter.ConvertFromString("#252525")
        $Column15.Background = $brushConverter.ConvertFromString("#252525")
        $Column16.Background = $brushConverter.ConvertFromString("#252525")
        $Column17.Background = $brushConverter.ConvertFromString("#252525")
        $Column18.Background = $brushConverter.ConvertFromString("#252525")
        $Column19.Background = $brushConverter.ConvertFromString("#252525")
        $Column20.Background = $brushConverter.ConvertFromString("#252525")
        $btnview0.Background = $brushConverter.ConvertFromString("#252525")
        $btnview1.Background = $brushConverter.ConvertFromString("#252525")
        $btnview2.Background = $brushConverter.ConvertFromString("#252525")
        $btnview3.Background = $brushConverter.ConvertFromString("#252525")
        $btnview4.Background = $brushConverter.ConvertFromString("#252525")
        $btnview5.Background = $brushConverter.ConvertFromString("#252525")
        $btnview6.Background = $brushConverter.ConvertFromString("#252525")
        $btnview7.Background = $brushConverter.ConvertFromString("#252525")
        $btnview8.Background = $brushConverter.ConvertFromString("#252525")
        $btnview9.Background = $brushConverter.ConvertFromString("#252525")
        $btnview10.Background = $brushConverter.ConvertFromString("#252525")
        $btnview11.Background = $brushConverter.ConvertFromString("#252525")
        $btnview12.Background = $brushConverter.ConvertFromString("#252525")
        $btnview13.Background = $brushConverter.ConvertFromString("#252525")
        $btnview14.Background = $brushConverter.ConvertFromString("#252525")
        $btnview15.Background = $brushConverter.ConvertFromString("#252525")
        $btnview16.Background = $brushConverter.ConvertFromString("#252525")
        $btnview17.Background = $brushConverter.ConvertFromString("#252525")
        $btnview18.Background = $brushConverter.ConvertFromString("#252525")
        $btnview19.Background = $brushConverter.ConvertFromString("#252525")
        $btnview20.Background = $brushConverter.ConvertFromString("#252525")
        $script:isDark = $true
    } else {
        $xamlForm.Background = $brushConverter.ConvertFromString("#555555")
        $btnExport.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $btnDarkMode.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $TopColumn.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $btnRefresh.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $btnAbout.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $DataGrid.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $txtSearch.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $search.Foreground = $brushConverter.ConvertFromString("#000000")
        $btnRefresh.Foreground = $brushConverter.ConvertFromString("#000000")
        $btnExport.Foreground = $brushConverter.ConvertFromString("#000000")
        $btnAbout.Foreground = $brushConverter.ConvertFromString("#000000")
        $btnDarkMode.Foreground = $brushConverter.ConvertFromString("#000000")
        $domain.Foreground = $brushConverter.ConvertFromString("#000000")
        $lblDomainName.Foreground = $brushConverter.ConvertFromString("#000000")
        $separator.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtSearch.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtSearch.BorderBrush = $brushConverter.ConvertFromString("#000000")
        $txtblk0.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtTotalCount.Foreground = $brushConverter.ConvertFromString("#000000")
        $btnview0.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtblk1.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtDisabled.Foreground = $brushConverter.ConvertFromString("#000000")
        $btnview1.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtblk2.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtInactiveUser.Foreground = $brushConverter.ConvertFromString("#000000")
        $btnview2.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtblk3.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtDormant.Foreground = $brushConverter.ConvertFromString("#000000")
        $btnview3.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtblk4.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtExpiredUser.Foreground = $brushConverter.ConvertFromString("#000000")
        $btnview4.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtblk5.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtLockedUser.Foreground = $brushConverter.ConvertFromString("#000000")
        $btnview5.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtblk6.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtAdminCount.Foreground = $brushConverter.ConvertFromString("#000000")
        $btnview6.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtblk7.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtsIDHistory.Foreground = $brushConverter.ConvertFromString("#000000")
        $btnview7.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtblk8.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtSPNs.Foreground = $brushConverter.ConvertFromString("#000000")
        $btnview8.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtblk9.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtTotalGroup.Foreground = $brushConverter.ConvertFromString("#000000")
        $btnview9.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtblk10.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtAdmins.Foreground = $brushConverter.ConvertFromString("#000000")
        $btnview10.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtblk11.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtDA.Foreground = $brushConverter.ConvertFromString("#000000")
        $btnview11.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtblk12.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtEA.Foreground = $brushConverter.ConvertFromString("#000000")
        $btnview12.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtblk13.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtPrivGroup.Foreground = $brushConverter.ConvertFromString("#000000")
        $btnview13.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtblk14.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtEmptyGroup.Foreground = $brushConverter.ConvertFromString("#000000")
        $btnview14.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtblk15.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtComputer.Foreground = $brushConverter.ConvertFromString("#000000")
        $btnview15.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtblk16.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtDC.Foreground = $brushConverter.ConvertFromString("#000000")
        $btnview16.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtblk17.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtInactiveComputer.Foreground = $brushConverter.ConvertFromString("#000000")
        $btnview17.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtblk18.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtDisabledComputer.Foreground = $brushConverter.ConvertFromString("#000000")
        $btnview18.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtblk19.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtGpo.Foreground = $brushConverter.ConvertFromString("#000000")
        $btnview19.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtblk20.Foreground = $brushConverter.ConvertFromString("#000000")
        $txtDeletedObj.Foreground = $brushConverter.ConvertFromString("#000000")
        $btnview20.Foreground = $brushConverter.ConvertFromString("#000000")
        $Column0.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $Column1.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $Column2.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $Column3.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $Column4.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $Column5.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $Column6.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $Column7.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $Column8.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $Column9.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $Column10.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $Column11.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $Column12.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $Column13.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $Column14.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $Column15.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $Column16.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $Column17.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $Column18.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $Column19.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $Column20.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $btnview0.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $btnview1.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $btnview2.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $btnview3.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $btnview4.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $btnview5.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $btnview6.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $btnview7.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $btnview8.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $btnview9.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $btnview10.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $btnview11.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $btnview12.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $btnview13.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $btnview14.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $btnview15.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $btnview16.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $btnview17.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $btnview18.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $btnview19.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $btnview20.Background = $brushConverter.ConvertFromString("#f5f5f5")
        $script:isDark = $false
    }
})

# Import Active directory Objects
$collectionView = [System.Windows.Data.CollectionViewSource]::GetDefaultView($userCollection)
$DataGrid.ItemsSource = $collectionView
   
function Get-DisabledUser
    {
        $userData = Get-ADUser -Filter 'Enabled -eq $false -AND Name -ne "Guest" -AND Name -ne "krbtgt"' -Properties * |
                    Select-Object Name, SamAccountName, Enabled, Mail, Department, PasswordLastSet, LastLogonDate, DistinguishedName, SID, whenChanged, whenCreated |
                    Sort-Object -Property Name
        $userCollection = [System.Collections.ArrayList]@($userData)

        $collectionView1 = [System.Windows.Data.CollectionViewSource]::GetDefaultView($userCollection)
        $DataGrid.ItemsSource = $collectionView1
    }

function Get-InactiveUser
    {
        $when = [DateTime]::Today.AddDays(-90)
        $userData = Get-ADUser -Filter '(LastLogonTimestamp -lt $when) -AND (Name -ne "krbtgt" -AND Name -ne "Guest") -AND (Enabled -eq $true)' `
                               -Properties * | Select-Object Name, SamAccountName, Enabled, Department, DistinguishedName, SID, PasswordLastSet, LastLogonDate, @{N="LastLogonTimestamp";E={[datetime]::FromFileTime($_.LastLogonTimestamp)}}, whenCreated
        $userCollection = [System.Collections.ArrayList]@($userData)

        $collectionView2 = [System.Windows.Data.CollectionViewSource]::GetDefaultView($userCollection)
        $DataGrid.ItemsSource = $collectionView2
    }

function Get-DormantAccount
    {
        $when = [DateTime]::Today.AddDays(-270)
        $userData = Get-ADUser -Filter '(LastLogonTimestamp -lt $when) -AND (Name -ne "krbtgt" -AND Name -ne "Guest") -AND (Enabled -eq $true)' `
                               -Properties * | Select-Object Name, SamAccountName, Enabled,Department, DistinguishedName, PasswordLastSet, LastLogonDate, @{N="LastLogonTimestamp";E={[datetime]::FromFileTime($_.LastLogonTimestamp)}}, whenCreated
        $userCollection = [System.Collections.ArrayList]@($userData)

        $collectionView3 = [System.Windows.Data.CollectionViewSource]::GetDefaultView($userCollection)
        $DataGrid.ItemsSource = $collectionView3
    }

function Get-ExpiredUser
    {
        $userData = Get-ADUser -Filter * -Properties * | Where-Object AccountExpirationDate -ne $null | Select-Object Name, SamAccountName, Enabled, Department, PasswordLastSet, LastLogonDate, AccountExpirationDate, SID, DistinguishedName, whenChanged, whenCreated | Sort-Object -Property Name
        $userCollection = [System.Collections.ArrayList]@($userData)

        $collectionView4 = [System.Windows.Data.CollectionViewSource]::GetDefaultView($userCollection)
        $DataGrid.ItemsSource = $collectionView4
    }

function Get-LockedUser 
    {
        $userDate = Get-ADUser -Filter * -Properties * | Where-Object LockedOut -eq $true  | Select-Object Name, SamAccountName, Enabled, Department, LockedOut, LastLogonDate, AccountLockoutTime, LastBadPasswordAttempt, badPwdCount, BadLogonCount, DistinguishedName, SID, whenChanged, whenCreated | Sort-Object -Property Name
        $userCollection = [System.Collections.ArrayList]@($userDate)

        $collectionView5 = [System.Windows.Data.CollectionViewSource]::GetDefaultView($userCollection)
        $DataGrid.ItemsSource = $collectionView5
    }

function Get-AdminCount
    {
        $userData = Get-ADUser -Filter 'AdminCount -eq "1" -AND Name -ne "krbtgt"' -Properties * | Select-Object Name, SamAccountName, Enabled, Department, AdminCount, SmartcardLogonRequired, AccountNotDelegated, PasswordLastSet, LastLogonDate, DistinguishedName, SID, whenChanged | Sort-Object -Property Name
        $userCollection = [System.Collections.ArrayList]@($userData)

        $collectionView6 = [System.Windows.Data.CollectionViewSource]::GetDefaultView($userCollection)
        $DataGrid.ItemsSource = $collectionView6
    }

function Get-UsersIDHistory
    {
        $userData = Get-ADUser -filter {(SIDHistory -like "*")} -Properties * |
                    Select-Object Name, SamAccountName, Enabled, Department, PasswordLastSet, LastLogonDate, SID, @{Name = 'SIDHistory';Expression = {($_.SIDHistory) -join ';' }}, DistinguishedName, whenChanged |
                    Sort-Object -Property Name
        $userCollection = [System.Collections.ArrayList]@($userData)

        $collectionView7 = [System.Windows.Data.CollectionViewSource]::GetDefaultView($userCollection)
        $DataGrid.ItemsSource = $collectionView7
    }

function Get-UserSPNs
    {
        $userData = Get-ADUser -filter {(ServicePrincipalName -like "*") -AND (Name -ne "krbtgt")} -Properties * | 
                    Select-Object Name, SamAccountName, Enabled, Department, PasswordLastSet, LastLogonDate, @{Name = 'ServicePrincipalName';Expression = {($_.ServicePrincipalName) -join ';' }}, SID, DistinguishedName, whenChanged |
                    Sort-Object Name
        $userCollection = [System.Collections.ArrayList]@($userData)

        $collectionView8 = [System.Windows.Data.CollectionViewSource]::GetDefaultView($userCollection)
        $DataGrid.ItemsSource = $collectionView8
    }

$collectionView9 = [System.Windows.Data.CollectionViewSource]::GetDefaultView($groupCollection)
$DataGrid.ItemsSource = $collectionView9

function Get-AdmMembers
    {
        $groupData = @(Get-ADGroupMember -Identity $AdmSid | Select-Object Name, SamAccountName, DistinguishedName, SID | Sort-Object Name)
        $groupCollection = [System.Collections.ArrayList]@($groupData)

        $collectionView10 = [System.Windows.Data.CollectionViewSource]::GetDefaultView($groupCollection)
        $DataGrid.ItemsSource = $collectionView10
    }

function Get-DAMembers
    {
        $groupData = @(Get-ADGroupMember -Identity $DASid | Select-Object Name, SamAccountName, DistinguishedName, SID | Sort-Object Name)
        $groupCollection = [System.Collections.ArrayList]@($groupData)

        $collectionView11 = [System.Windows.Data.CollectionViewSource]::GetDefaultView($groupCollection)
        $DataGrid.ItemsSource = $collectionView11
    }

function Get-EAMembers
    {
        $groupData = @(Get-ADGroupMember -Identity $EASid | Select-Object Name, SamAccountName, DistinguishedName, SID | Sort-Object Name)
        $groupCollection = [System.Collections.ArrayList]@($groupData)

        $collectionView12 = [System.Windows.Data.CollectionViewSource]::GetDefaultView($groupCollection)
        $DataGrid.ItemsSource = $collectionView12
    }

function Get-PrivilegedGroup
    {
        $groupData = Get-ADGroup -Filter * -Properties * | Where-Object AdminCount -eq 1 | Select-Object Name, SamAccountName, AdminCount, isCriticalSystemObject, GroupCategory, GroupScope, DistinguishedName, SID, whenChanged | Sort-Object Name
        $groupCollection = [System.Collections.ArrayList]@($groupData)

        $collectionView13 = [System.Windows.Data.CollectionViewSource]::GetDefaultView($groupCollection)
        $DataGrid.ItemsSource = $collectionView13
    }

function Get-EmptyGroup
    {
        $groupData = Get-ADGroup -Filter {Members -notlike "*"} -Properties * | Select-Object Name, SamAccountName, isCriticalSystemObject, GroupCategory, GroupScope, DistinguishedName, SID, whenCreated | Sort-Object Name
        $groupCollection = [System.Collections.ArrayList]@($groupData)

        $collectionView14 = [System.Windows.Data.CollectionViewSource]::GetDefaultView($groupData)
        $DataGrid.ItemsSource = $collectionView14
    }

$collectionView15 = [System.Windows.Data.CollectionViewSource]::GetDefaultView($computerCollection)
$DataGrid.ItemsSource = $collectionView15

function Get-AllDController
    {
        $computerData = Get-ADDomainController -Filter * | Select-Object Name, Domain, HostName, IPv4Address, Enabled, Site, IsReadOnly, IsGlobalCatalog, OperatingSystem, @{Name = 'OperationMasterRoles';Expression = {($_.OperationMasterRoles) -join ';' }} | Sort-Object -Property Name
        $computerCollection = [System.Collections.ArrayList]@($computerData)

        $collectionView16 = [System.Windows.Data.CollectionViewSource]::GetDefaultView($computerCollection)
        $DataGrid.ItemsSource = $collectionView16
    }

function Get-InactiveComputer
    {
        $when = ([datetime]::Now - [timespan]::Parse("60")).ToFileTime()
        $computerData = Get-ADComputer -Filter * -Properties * | Where-Object {($_.lastLogonTimestamp -lt $when) -or ($_.lastLogonTimestamp -eq $null)} | 
                                        Select-Object Name, Enabled, PasswordLastSet, @{N="LastLogonTimestamp";E={[datetime]::FromFileTime($_.LastLogonTimestamp)}}, OperatingSystem, DistinguishedName, whenCreated |
                                        Sort-Object -Property Name
        $computerCollection = [System.Collections.ArrayList]@($computerData)

        $collectionView17 = [System.Windows.Data.CollectionViewSource]::GetDefaultView($computerData)
        $DataGrid.ItemsSource = $collectionView17
    }

function Get-DisabledComputer 
    {
        $computerData = Get-ADComputer -Filter 'Enabled -eq $false' -Properties * | Select-Object Name, Enabled, SamAccountName, LastLogonDate, PasswordLastSet, OperatingSystem, DistinguishedName, whenChanged, whenCreated | Sort-Object -Property Name
        $computerCollection = [System.Collections.ArrayList]@($computerData)

        $collectionView18 = [System.Windows.Data.CollectionViewSource]::GetDefaultView($computerCollection)
        $DataGrid.ItemsSource = $collectionView18
    }

$collectionView19 = [System.Windows.Data.CollectionViewSource]::GetDefaultView($gpoCollection)
$DataGrid.ItemsSource = $collectionView19

$collectionView20 = [System.Windows.Data.CollectionViewSource]::GetDefaultView($objCollection)
$DataGrid.ItemsSource = $collectionView20

# Code of the buttons view all
function Get-View0 {
    try {
        $btnview0.IsEnabled = $false
        $btnview0.Content   = "Loading..."
    }
    catch {
        [System.Windows.MessageBox]::Show("Error fetching AD users: $_", "Error", "OK", "Error")
    }
    finally {
        $btnview0.IsEnabled = $true
        $btnview0.Content   = "view all"
    }
}

function Get-View1 {
    try {
        $btnview1.IsEnabled = $false
        $btnview1.Content   = "Loading..."
        Get-DisabledUser
    }
    catch {
        [System.Windows.MessageBox]::Show("Error fetching AD users: $_", "Error", "OK", "Error")
    }
    finally {
        $btnview1.IsEnabled = $true
        $btnview1.Content   = "view all"
    }
}

function Get-View2 {
    try {
        $btnview2.IsEnabled = $false
        $btnview2.Content   = "Loading..."
        Get-InactiveUser
    }
    catch {
        [System.Windows.MessageBox]::Show("Error fetching AD users: $_", "Error", "OK", "Error")
    }
    finally {
        $btnview2.IsEnabled = $true
        $btnview2.Content   = "view all"
    }
}

function Get-View3 {
    try {
        $btnview3.IsEnabled = $false
        $btnview3.Content   = "Loading..."
        Get-DormantAccount
    }
    catch {
        [System.Windows.MessageBox]::Show("Error fetching AD users: $_", "Error", "OK", "Error")
    }
    finally {
        $btnview3.IsEnabled = $true
        $btnview3.Content   = "view all"
    }
}

function Get-View4 {
    try {
        $btnview4.IsEnabled = $false
        $btnview4.Content   = "Loading..."
        Get-ExpiredUser
    }
    catch {
        [System.Windows.MessageBox]::Show("Error fetching AD users: $_", "Error", "OK", "Error")
    }
    finally {
        $btnview4.IsEnabled = $true
        $btnview4.Content   = "view all"
    }
}

function Get-View5 {
    try {
        $btnview5.IsEnabled = $false
        $btnview5.Content   = "Loading..."
        Get-LockedUser
    }
    catch {
        [System.Windows.MessageBox]::Show("Error fetching AD users: $_", "Error", "OK", "Error")
    }
    finally {
        $btnview5.IsEnabled = $true
        $btnview5.Content   = "view all"
    }
}

function Get-View6 {
    try {
        $btnview6.IsEnabled = $false
        $btnview6.Content   = "Loading..."
        Get-AdminCount
    }
    catch {
        [System.Windows.MessageBox]::Show("Error fetching AD users: $_", "Error", "OK", "Error")
    }
    finally {
        $btnview6.IsEnabled = $true
        $btnview6.Content   = "view all"
    }
}

function Get-View7 {
    try {
        $btnview7.IsEnabled = $false
        $btnview7.Content   = "Loading..."
        Get-UsersIDHistory
    }
    catch {
        [System.Windows.MessageBox]::Show("Error fetching AD users: $_", "Error", "OK", "Error")
    }
    finally {
        $btnview7.IsEnabled = $true
        $btnview7.Content   = "view all"
    }
}

function Get-View8 {
    try {
        $btnview8.IsEnabled = $false
        $btnview8.Content   = "Loading..."
        Get-UserSPNs
    }
    catch {
        [System.Windows.MessageBox]::Show("Error fetching AD users: $_", "Error", "OK", "Error")
    }
    finally {
        $btnview8.IsEnabled = $true
        $btnview8.Content   = "view all"
    }
}

function Get-View9 {
    try {
        $btnview9.IsEnabled = $false
        $btnview9.Content   = "Loading..."
    }
    catch {
        [System.Windows.MessageBox]::Show("Error fetching AD groups: $_", "Error", "OK", "Error")
    }
    finally {
        $btnview9.IsEnabled = $true
        $btnview9.Content   = "view all"
    }
}

function Get-View10 {
    try {
        $btnview10.IsEnabled = $false
        $btnview10.Content   = "Loading..."
        Get-AdmMembers
    }
    catch {
        [System.Windows.MessageBox]::Show("Error fetching AD groups: $_", "Error", "OK", "Error")
    }
    finally {
        $btnview10.IsEnabled = $true
        $btnview10.Content   = "view all"
    }
}

function Get-View11 {
    try {
        $btnview11.IsEnabled = $false
        $btnview11.Content   = "Loading..."
        Get-DAMembers
    }
    catch {
        [System.Windows.MessageBox]::Show("Error fetching AD groups: $_", "Error", "OK", "Error")
    }
    finally {
        $btnview11.IsEnabled = $true
        $btnview11.Content   = "view all"
    }
}

function Get-View12 {
    try {
        $btnview12.IsEnabled = $false
        $btnview12.Content   = "Loading..."
        Get-EAMembers
    }
    catch {
        [System.Windows.MessageBox]::Show("Error fetching AD groups: $_", "Error", "OK", "Error")
    }
    finally {
        $btnview12.IsEnabled = $true
        $btnview12.Content   = "view all"
    }
}

function Get-View13 {
    try {
        $btnview13.IsEnabled = $false
        $btnview13.Content   = "Loading..."
        Get-PrivilegedGroup
    }
    catch {
        [System.Windows.MessageBox]::Show("Error fetching AD groups: $_", "Error", "OK", "Error")
    }
    finally {
        $btnview13.IsEnabled = $true
        $btnview13.Content   = "view all"
    }
}

function Get-View14 {
    try {
        $btnview14.IsEnabled = $false
        $btnview14.Content   = "Loading..."
        Get-EmptyGroup
    }
    catch {
        [System.Windows.MessageBox]::Show("Error fetching AD groups: $_", "Error", "OK", "Error")
    }
    finally {
        $btnview14.IsEnabled = $true
        $btnview14.Content   = "view all"
    }
}

function Get-View15 {
    try {
        $btnview15.IsEnabled = $false
        $btnview15.Content   = "Loading..."
    }
    catch {
        [System.Windows.MessageBox]::Show("Error fetching AD computers: $_", "Error", "OK", "Error")
    }
    finally {
        $btnview15.IsEnabled = $true
        $btnview15.Content   = "view all"
    }
}

function Get-View16 {
    try {
        $btnview16.IsEnabled = $false
        $btnview16.Content   = "Loading..."
        Get-AllDController
    }
    catch {
        [System.Windows.MessageBox]::Show("Error fetching AD computers: $_", "Error", "OK", "Error")
    }
    finally {
        $btnview16.IsEnabled = $true
        $btnview16.Content   = "view all"
    }
}

function Get-View17 {
    try {
        $btnview17.IsEnabled = $false
        $btnview17.Content   = "Loading..."
        Get-InactiveComputer
    }
    catch {
        [System.Windows.MessageBox]::Show("Error fetching AD computers: $_", "Error", "OK", "Error")
    }
    finally {
        $btnview17.IsEnabled = $true
        $btnview17.Content   = "view all"
    }
}

function Get-View18 {
    try {
        $btnview18.IsEnabled = $false
        $btnview18.Content   = "Loading..."
        Get-DisabledComputer
    }
    catch {
        [System.Windows.MessageBox]::Show("Error fetching AD computers: $_", "Error", "OK", "Error")
    }
    finally {
        $btnview18.IsEnabled = $true
        $btnview18.Content   = "view all"
    }
}

function Get-View19 {
    try {
        $btnview19.IsEnabled = $false
        $btnview19.Content   = "Loading..."
    }
    catch {
        [System.Windows.MessageBox]::Show("Error fetching AD GPOs: $_", "Error", "OK", "Error")
    }
    finally {
        $btnview19.IsEnabled = $true
        $btnview19.Content   = "view all"
    }
}

function Get-View20 {
    try {
        $btnview20.IsEnabled = $false
        $btnview20.Content   = "Loading..."
    }
    catch {
        [System.Windows.MessageBox]::Show("Error fetching AD deleted Objects: $_", "Error", "OK", "Error")
    }
    finally {
        $btnview20.IsEnabled = $true
        $btnview20.Content   = "view all"
    }
}

# Export Codes
$btnExport.Add_Click({
    # Open File Save Dialog
    $saveFileDialog = New-Object Microsoft.Win32.SaveFileDialog
    $saveFileDialog.Filter = "CSV File (*.csv)|*.csv"
    $saveFileDialog.FileName = "ExportObject.csv"

    if ($saveFileDialog.ShowDialog() -eq $true) {
        $filePath = $saveFileDialog.FileName

        $gridItems = @($DataGrid.ItemsSource)

        if ($gridItems.Count -gt 0) {
            $gridItems | Export-Csv -Path $filePath -NoTypeInformation -Encoding UTF8

            if (Test-Path -Path $filePath) {
                [System.Windows.MessageBox]::Show("Successfully exported $($gridItems.Count) rows to:`n$filePath", "Export Complete", "OK", "Information")
            }
        } else {
            [System.Windows.MessageBox]::Show("No data available in the grid to export.", "Export Warning", "OK", "Warning")
        }
    }
})

function Show-About {
[xml]$xaml = @"
<Window 
        xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="About" Height="250" Width="300" ResizeMode="NoResize" WindowStartupLocation="CenterScreen" >
    <Grid Background="White">
        <StackPanel HorizontalAlignment="Center" VerticalAlignment="Center">
            <TextBlock Text="AD Object View" FontSize="18" FontWeight="Bold" Foreground="Black" TextAlignment="Center"/>
            <TextBlock Text="Version 1.0.0" FontSize="14" Foreground="Gray" TextAlignment="Center" Margin="0,5,0,5"/>
            <TextBlock Text="Developed by Marlyns NKUNGA" FontSize="14" Foreground="Black" TextAlignment="Center"/>
            <TextBlock Text="Free, open source" FontSize="14" Foreground="Black" TextAlignment="Center"/>
            <TextBlock Text="Copyright © 2026" FontSize="12" Foreground="Gray" TextAlignment="Center"/>
            <Button Name="btnClose" Content="Close" Width="100" Height="30" Margin="10" HorizontalAlignment="Center"/>
        </StackPanel>
    </Grid>
</Window>
"@
    # Clean the code and load window
    $reader = (New-Object System.Xml.XmlNodeReader $xaml)
    $About = [Windows.Markup.XamlReader]::Load($reader)

    # Close About Window
    $btnClose = $About.FindName("btnClose")
    $btnClose.Add_Click({$About.Close()})

    # Show the informations
    $About.ShowDialog()
}

# Search codes
function Get-txtSearch {
    if ($dataGrid.ItemsSource = $collectionView){
        $txtSearch.Add_TextChanged({
            $searchText = $txtSearch.Text.Trim()
            if ([string]::IsNullOrWhiteSpace($searchText)) {
                $collectionView.Filter = $null
            } else {
                $collectionView.Filter = [Predicate[Object]]{
                    param($item)
                    return ($item.Name -like "*$searchText*") -or ($item.SamAccountName -like "*$searchText*") -or ($item.Enabled -like "*$searchText*") -or ($item.Department -like "*$searchText*") -or ($item.whenCreated -like "*$searchText*")
                }
            } 
            $collectionView.Refresh()
        })
    }
}
Get-txtSearch

# Buttons 
$btnAbout.add_click({Show-About})
$btnview0.add_click({Get-view0
                     Get-txtSearch})
$btnview1.add_click({Get-view1})
$btnview2.add_click({Get-view2})
$btnview3.add_click({Get-view3})
$btnview4.add_click({Get-view4})
$btnview5.add_click({Get-view5})
$btnview6.add_click({Get-view6})
$btnview7.add_click({Get-view7})
$btnview8.add_click({Get-view8})
$btnview9.add_click({
    Get-view9
    if ($dataGrid.ItemsSource = $collectionView9)
           {
            $txtSearch.Add_TextChanged({
                $searchText = $txtSearch.Text.Trim()
                if ([string]::IsNullOrWhiteSpace($searchText)) {
                    $collectionView9.Filter = $null
                } else {
                    $collectionView9.Filter = [Predicate[Object]]{
                        param($item)
                        return ($item.Name -like "*$searchText*") -or ($item.SamAccountName -like "*$searchText*") -or ($item.isCriticalSystemObject -like "*$searchText*") -or ($item.WhenChanged -like "*$searchText*")
                    }
                } 
                $collectionView9.Refresh()
            })
        }
})
$btnview10.add_click({Get-view10})
$btnview11.add_click({Get-view11})
$btnview12.add_click({Get-view12})
$btnview13.add_click({Get-view13})
$btnview14.add_click({Get-view14})
$btnview15.add_click({
    Get-view15
    if ($dataGrid.ItemsSource = $collectionView15)
           {
            $txtSearch.Add_TextChanged({
                $searchText = $txtSearch.Text.Trim()
                if ([string]::IsNullOrWhiteSpace($searchText)) {
                    $collectionView15.Filter = $null
                } else {
                    $collectionView15.Filter = [Predicate[Object]]{
                        param($item)
                        return ($item.Name -like "*$searchText*") -or ($item.SamAccountName -like "*$searchText*") -or ($item.Enabled -like "*$searchText*") -or ($item.OperatingSystem -like "*$searchText*")
                    }
                } 
                $collectionView15.Refresh()
            })
        }
})
$btnview16.add_click({Get-view16})
$btnview17.add_click({Get-view17})
$btnview18.add_click({Get-view18})
$btnview19.add_click({
    Get-view19
    if ($dataGrid.ItemsSource = $collectionView19)
           {
            $txtSearch.Add_TextChanged({
                $searchText = $txtSearch.Text.Trim()
                if ([string]::IsNullOrWhiteSpace($searchText)) {
                    $collectionView19.Filter = $null
                } else {
                    $collectionView19.Filter = [Predicate[Object]]{
                        param($item)
                        return ($item.Name -like "*$searchText*") -or ($item.LinkEnabled -like "*$searchText*") -or ($item.LinkEnforced -like "*$searchText*") -or ($item.CreationTime -like "*$searchText*") -or ($item.ModificationTime -like "*$searchText*")
                    }
                } 
                $collectionView19.Refresh()
            })
        }
})
$btnview20.add_click({
    Get-view20
    if ($dataGrid.ItemsSource = $collectionView20)
           {
            $txtSearch.Add_TextChanged({
                $searchText = $txtSearch.Text.Trim()
                if ([string]::IsNullOrWhiteSpace($searchText)) {
                    $collectionView20.Filter = $null
                } else {
                    $collectionView20.Filter = [Predicate[Object]]{
                        param($item)
                        return ($item.Name -like "*$searchText*") -or ($item.ObjectClass -like "*$searchText*")
                    }
                } 
                $collectionView20.Refresh()
            })
        }
})
$btnRefresh.add_click({Get-Refress
                       Get-View0
                       Get-txtSearch})
$xamlForm.ShowDialog() | Out-Null