# FiveM Report System

A comprehensive report management system for FiveM servers with staff moderation capabilities.

## Features

- **Report Submission**: Players can submit reports via `/report` command with categories (RDM, VDM, BUG, PUBG, QUESTION)
- **Staff Dashboard**: Access via `/reports` command for staff members
- **Chat System**: Real-time communication between reporters and staff
- **Moderation Tools**: /bring, /go, /revive, /freeze, /unfreeze, /mute, /unmute, /kill
- **Garage Teleport**: G category for teleporting players to garage
- **Staff Permission System**: `/giveperms` command for owner to assign staff roles
- **Orange Theme UI**: Professional and visually appealing interface

## Directory Structure

- `/client` - Client-side scripts
- `/server` - Server-side scripts
- `/shared` - Shared utilities and configuration
- `/html` - UI/NUI files

## Installation

1. Clone this repository
2. Add to your server.cfg: `ensure report-system`
3. Configure permissions in config.lua

## Commands

- `/report` - Open report submission panel
- `/reports` - Open staff dashboard (Staff only)
- `/giveperms [steam_id]` - Give staff permissions (Owner only)

## Configuration

Edit `shared/config.lua` to customize:
- Categories and their names
- Staff moderation commands
- Color schemes and UI styling
- Permission levels

## License

All rights reserved