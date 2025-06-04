#!/bin/bash
echo "🚀 Configurando ambiente Codex per StudySpot Flutter..."

# Update sistema
sudo apt-get update -y

# 1. INSTALLA NODE.JS (LTS)
echo "📦 Installando Node.js..."
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo apt-get install -y nodejs
echo "✅ Node.js $(node --version) e npm $(npm --version)"

# 2. INSTALLA FLUTTER
echo "📱 Installando Flutter..."
cd $HOME
wget -O flutter.tar.xz https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.16.5-stable.tar.xz
tar xf flutter.tar.xz
rm flutter.tar.xz

# 3. CONFIGURA CHROME PER FLUTTER WEB
echo "🌐 Installando Chrome per Flutter Web..."
wget -q -O - https://dl.google.com/linux/linux_signing_key.pub | sudo apt-key add -
echo "deb [arch=amd64] http://dl.google.com/linux/chrome/deb/ stable main" | sudo tee /etc/apt/sources.list.d/google-chrome.list
sudo apt-get update -y
sudo apt-get install -y google-chrome-stable

# 4. INSTALLA DIPENDENZE ANDROID (per build)
echo "🤖 Installando Android SDK..."
sudo apt-get install -y wget unzip openjdk-11-jdk
mkdir -p $HOME/android-sdk/cmdline-tools
cd $HOME/android-sdk/cmdline-tools
wget https://dl.google.com/android/repository/commandlinetools-linux-9477386_latest.zip
unzip commandlinetools-linux-9477386_latest.zip
mv cmdline-tools latest
rm commandlinetools-linux-9477386_latest.zip

# 5. INSTALLA FIREBASE & FLUTTERFIRE CLI
echo "🔥 Installando Firebase tools..."
npm install -g firebase-tools
dart pub global activate flutterfire_cli

# 6. CONFIGURA VARIABILI AMBIENTE
echo "🔧 Configurando environment..."
cat >> ~/.bashrc << 'EOF'

# === FLUTTER & DART ===
export PATH="$HOME/flutter/bin:$PATH"
export PATH="$HOME/.pub-cache/bin:$PATH"

# === ANDROID SDK ===
export ANDROID_HOME="$HOME/android-sdk"
export ANDROID_SDK_ROOT="$HOME/android-sdk"
export PATH="$ANDROID_HOME/cmdline-tools/latest/bin:$PATH"
export PATH="$ANDROID_HOME/platform-tools:$PATH"

# === JAVA ===
export JAVA_HOME="/usr/lib/jvm/java-11-openjdk-amd64"

# === CHROME PER FLUTTER WEB ===
export CHROME_EXECUTABLE="/usr/bin/google-chrome-stable"

# === FLUTTER WEB CONFIG ===
export FLUTTER_WEB_AUTO_DETECT=true
EOF

# Ricarica environment
source ~/.bashrc
export PATH="$HOME/flutter/bin:$PATH"
export PATH="$HOME/.pub-cache/bin:$PATH"
export ANDROID_HOME="$HOME/android-sdk"
export ANDROID_SDK_ROOT="$HOME/android-sdk"
export PATH="$ANDROID_HOME/cmdline-tools/latest/bin:$PATH"
export JAVA_HOME="/usr/lib/jvm/java-11-openjdk-amd64"
export CHROME_EXECUTABLE="/usr/bin/google-chrome-stable"

# 7. CONFIGURA ANDROID SDK
echo "📲 Configurando Android SDK..."
yes | sdkmanager --licenses 2>/dev/null
sdkmanager "platform-tools" "platforms;android-33" "build-tools;33.0.0" 2>/dev/null

# 8. ABILITA FLUTTER WEB
echo "🌐 Abilitando Flutter Web..."
flutter config --enable-web

# 9. VERIFICA INSTALLAZIONE
echo "✅ Verificando setup..."
flutter doctor
echo "📦 Node: $(node --version)"
echo "📦 npm: $(npm --version)"
echo "🔥 Firebase: $(firebase --version)"

echo "🎉 Setup completato! Riavvia il terminale o esegui 'source ~/.bashrc'"