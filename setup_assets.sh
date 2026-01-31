#!/bin/bash
ASSETS_DIR="/Users/bakiucan/Documents/GoldMinerApp/GoldMinersApp/GoldMinersApp/Application/Assets.xcassets"

# Function to setup imageset
setup_imageset() {
    NAME=$1
    FILE=$2
    mkdir -p "$ASSETS_DIR/$NAME.imageset"
    mv "$FILE" "$ASSETS_DIR/$NAME.imageset/$NAME.png"
    
    # Create Contents.json
    cat > "$ASSETS_DIR/$NAME.imageset/Contents.json" <<EOF
{
  "images" : [
    {
      "filename" : "$NAME.png",
      "idiom" : "universal",
      "scale" : "1x"
    },
    {
      "idiom" : "universal",
      "scale" : "2x"
    },
    {
      "idiom" : "universal",
      "scale" : "3x"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
EOF
}

setup_imageset "Gold" "Gold.png"
setup_imageset "Rock" "Rock.png"
setup_imageset "Rock_2" "Rock_2.png"
setup_imageset "Claw" "Claw.png"
setup_imageset "Miner" "Miner.png"
setup_imageset "TopHUD" "TopHUD.png"
setup_imageset "Diamond" "Diamond.png"
setup_imageset "MysteryBag" "MysteryBag.png"
setup_imageset "Background" "Background.png"

echo "Assets organized."
