{
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = true;
      cleanup = "uninstall";
    };
    taps = [
      # Tap for leaf
      "deepanshumishraa/tap"
    ];
    brews = [
      # Terminal reader for PDFs, Markdown, diffs and more
      "deepanshumishraa/tap/leaf"
      # Deep clean and optimize your Mac
      "mole"
      # Pinentry for GPG on Mac
      "pinentry-mac"
    ];
    casks = [
      # GPU-accelerated terminal emulator
      "alacritty"
      # Chromium based browser
      "arc"
      # App for managing battery charging. (Also installs a CLI on first use.)
      "battery"
      # Desktop password and login vault
      "bitwarden"
      # Terminal-based AI coding assistant
      "claude-code"
      # Write, edit, and chat about your code with AI (formerly Cursor)
      "grok-build-app"
      # Command-line agent for Cursor
      "cursor-cli"
      # Dia browser
      "thebrowsercompany-dia"
      "font-udev-gothic-nf"
      # Web browser
      "google-chrome"
      # Japanese input software
      "google-japanese-ime"
      # Software for Logitech devices
      "logi-options+"
      # Knowledge base that works on top of a local folder of plain text Markdown files
      "obsidian"
      # Replacement for Docker Desktop
      "orbstack"
      # Collaboration platform for API development
      "postman"
      # Control your tools with a few keystrokes
      "raycast"
      # Team communication and collaboration software
      "slack"
      # Open-source code editor
      "visual-studio-code"
      # Multiplayer code editor
      "zed"
    ];
  };
}
