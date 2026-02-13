# cellular.nvim 🧬

A high-performance, visually stunning Conway's Game of Life implementation for Neovim, rendered entirely within a floating window using Braille patterns for high-resolution density.

## ✨ Features

+ 🖥️ High-Res Rendering: Uses Unicode Braille patterns (⠿) to pack 8 cells into a single character space (2x4 grid).
+ 🪟 Floating Window: Runs in a non-intrusive, centered floating window.
+ 🌈 Dynamic Colors: Randomized syntax highlighting for a "Cyberpunk" aesthetic.
+ ⚡ Optimized Loop: Powered by luv (libuv) timers for smooth, non-blocking performance.
+ 🔄 Interactive: Restart with new random seeds or quit instantly with hotkeys.

## 📦 Installation

Using lazy.nvim:

```lua
{
    "tasteSoGood/cellular.nvim",
    cmd = { "CellularStart" },
    config = function()
        require("cellular").setup()
    end,
}
```

Using packer.nvim:

```lua
use {
    'tasteSoGood/cellular.nvim',
    config = function()
        require('cellular').setup()
    end
}
```

## 🎮 Usage

Once installed, use the following command to start the simulation:

```vim
:CellularStart
```

## Keybindings (Inside the Window)

Key	Action

r	Restart: Re-seed the grid and start over
q	Quit: Stop the timer and close the window

## 🛠️ Configuration (Optional)

You can pass options to the start function if you want to customize the grid size or speed:

```lua
-- Default setup
require('cellular').start({
    width = 60,   -- Window width
    height = 20,  -- Window height
    speed = 100,  -- Update interval in ms
})
```

