# PowerShell Script to download Mulish font family from Google Fonts GitHub repository
$fontsDir = "assets/fonts"
if (!(Test-Path -Path $fontsDir)) {
    New-Item -ItemType Directory -Force -Path $fontsDir
}

$fonts = @(
    "Mulish-Light.ttf",
    "Mulish-LightItalic.ttf",
    "Mulish-Regular.ttf",
    "Mulish-Italic.ttf",
    "Mulish-Medium.ttf",
    "Mulish-MediumItalic.ttf",
    "Mulish-SemiBold.ttf",
    "Mulish-SemiBoldItalic.ttf",
    "Mulish-Bold.ttf",
    "Mulish-BoldItalic.ttf",
    "Mulish-ExtraBold.ttf",
    "Mulish-ExtraBoldItalic.ttf",
    "Mulish-Black.ttf",
    "Mulish-BlackItalic.ttf"
)

foreach ($font in $fonts) {
    $url = "https://raw.githubusercontent.com/google/fonts/main/ofl/mulish/static/$font"
    $dest = "$fontsDir/$font"
    Write-Host "Downloading $font..."
    curl.exe -L -s -o $dest $url
}

Write-Host "All fonts downloaded successfully!"
