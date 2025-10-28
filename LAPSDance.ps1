<#
.SYNOPSIS
    This script is a replacement for the LAPS UI program.
    It uses the "Consolas" font which is much more readable

.DESCRIPTION
    This script should be identical to the LAPS UI software.

.AUTHOR
    Todd Charlton (todd.charlton@gmail.com)

.NOTES
    Last modified: Octobe 28, 2025
    Version: 1.0
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Form constants
$leftMargin = 20
$labelWidth = 120
$inputWidth = 280
$inputLeft = $leftMargin + $labelWidth

# Create the form
$form = New-Object System.Windows.Forms.Form
$form.Text = "LAPS Password Viewer"
$form.Size = New-Object System.Drawing.Size(450,280)
$form.StartPosition = "CenterScreen"
$form.AutoScaleMode = [System.Windows.Forms.AutoScaleMode]::Dpi

# Computer name label and textbox
$label = New-Object System.Windows.Forms.Label
$label.Text = "Computer Name:"
$label.Location = New-Object System.Drawing.Point($leftMargin,20)
$label.Size = New-Object System.Drawing.Size($labelWidth,20)
$form.Controls.Add($label)

$computerBox = New-Object System.Windows.Forms.TextBox
$computerBox.Location = New-Object System.Drawing.Point($inputLeft,18)
$computerBox.Size = New-Object System.Drawing.Size($inputWidth,20)
$form.Controls.Add($computerBox)

# Password label and textbox
$passwordLabel = New-Object System.Windows.Forms.Label
$passwordLabel.Text = "Password:"
$passwordLabel.Location = New-Object System.Drawing.Point($leftMargin,60)
$passwordLabel.Size = New-Object System.Drawing.Size($labelWidth,20)
$form.Controls.Add($passwordLabel)

$passwordBox = New-Object System.Windows.Forms.TextBox
$passwordBox.Location = New-Object System.Drawing.Point($inputLeft,58)
$passwordBox.Size = New-Object System.Drawing.Size($inputWidth,25)
$passwordBox.ReadOnly = $true
$passwordBox.Font = New-Object System.Drawing.Font("Consolas", 12, [System.Drawing.FontStyle]::Regular)
$passwordBox.UseSystemPasswordChar = $false
$passwordBox.Multiline = $false
$passwordBox.ScrollBars = "None"
$form.Controls.Add($passwordBox)

# Expiration label and textbox
$expiryLabel = New-Object System.Windows.Forms.Label
$expiryLabel.Text = "Password Expires:"
$expiryLabel.Location = New-Object System.Drawing.Point($leftMargin,100)
$expiryLabel.Size = New-Object System.Drawing.Size($labelWidth,20)
$form.Controls.Add($expiryLabel)

$expiryBox = New-Object System.Windows.Forms.TextBox
$expiryBox.Location = New-Object System.Drawing.Point($inputLeft,98)
$expiryBox.Size = New-Object System.Drawing.Size($inputWidth,20)
$expiryBox.ReadOnly = $true
$form.Controls.Add($expiryBox)

# New expiration label and DateTimePicker
$newExpiryLabel = New-Object System.Windows.Forms.Label
$newExpiryLabel.Text = "Set New Expiry:"
$newExpiryLabel.Location = New-Object System.Drawing.Point($leftMargin,140)
$newExpiryLabel.Size = New-Object System.Drawing.Size($labelWidth,20)
$form.Controls.Add($newExpiryLabel)

$newExpiryPicker = New-Object System.Windows.Forms.DateTimePicker
$newExpiryPicker.Location = New-Object System.Drawing.Point($inputLeft,138)
$newExpiryPicker.Size = New-Object System.Drawing.Size($inputWidth,20)
$form.Controls.Add($newExpiryPicker)

# Get Password button
$getButton = New-Object System.Windows.Forms.Button
$getButton.Text = "Get Password"
$getButton.Location = New-Object System.Drawing.Point(60,180)
$getButton.Size = New-Object System.Drawing.Size(120,30)
$form.Controls.Add($getButton)

# Set Expiry button
$setButton = New-Object System.Windows.Forms.Button
$setButton.Text = "Set Expiry"
$setButton.Location = New-Object System.Drawing.Point(250,180)
$setButton.Size = New-Object System.Drawing.Size(120,30)
$form.Controls.Add($setButton)

# Make ENTER key trigger Get Password
$form.AcceptButton = $getButton

# Get Password event
$getButton.Add_Click({
    $computerName = $computerBox.Text
    if (![string]::IsNullOrWhiteSpace($computerName)) {
        try {
            $pwd = Get-AdmPwdPassword -ComputerName $computerName
            $passwordBox.Text = $pwd.Password
            $expiryBox.Text = $pwd.ExpirationTimestamp.ToString("yyyy-MM-dd HH:mm:ss")
        } catch {
            $passwordBox.Text = "Error retrieving password"
            $expiryBox.Text = ""
        }
    } else {
        $passwordBox.Text = "Enter a computer name"
        $expiryBox.Text = ""
    }
})

# Set Expiry event
$setButton.Add_Click({
    $computerName = $computerBox.Text
    $newExpiry = $newExpiryPicker.Value
    if (![string]::IsNullOrWhiteSpace($computerName)) {
        try {
            Set-AdmPwdExpiration -ComputerName $computerName -Timestamp $newExpiry
            [System.Windows.Forms.MessageBox]::Show("New expiration set to $newExpiry", "Success", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Information)
        } catch {
            [System.Windows.Forms.MessageBox]::Show("Failed to set expiration", "Error", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error)
        }
    }
})

# Show the form
$form.Topmost = $true
$form.Add_Shown({$form.Activate()})
[void]$form.ShowDialog()