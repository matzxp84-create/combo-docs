# MkDocs Installation Scripts

This repository contains installation scripts and preset configurations for MkDocs documentation projects.

## Quick Start

### Interactive Installation

Run the interactive installation script:

```bash
chmod +x install_mkdocs.sh
./install_mkdocs.sh
```

The script will automatically change to the combo-docs root directory before executing, so you can run it from anywhere. When run from the install_mkdocs folder, it will navigate to the parent directory (combo-docs root) where all files will be created.

The script will guide you through:
- Theme selection (Material, ReadTheDocs, Bootswatch, Cinder, Windmill, or default)
- Plugin selection (search, minify, git integration, diagrams, macros, etc.)
- Preset selection (Minimal, Standard, Advanced, or Custom)
- Automatic configuration file generation

### Using Presets Directly

You can also use the preset configuration files directly:

```bash
# Copy a preset to mkdocs.yml (from combo-docs root directory)
cp install_mkdocs/presets/standard.yml mkdocs.yml

# Install dependencies
pip3 install -r requirements.txt
```

## Available Presets

### Minimal (`install_mkdocs/presets/minimal.yml`)
- Basic Material theme
- Built-in search
- Essential markdown extensions
- Perfect for simple documentation

### Standard (`install_mkdocs/presets/standard.yml`)
- Material theme with dark mode
- Search, minify, and git integration plugins
- Extended markdown features (tabs, task lists, admonitions)
- Recommended for most projects

### Advanced (`install_mkdocs/presets/advanced.yml`)
- Full Material theme features
- Multiple plugins (mermaid diagrams, macros, redirects)
- Complete markdown extension set
- Social links and versioning support
- Best for complex documentation projects

## Available Themes

1. **Material for MkDocs** (recommended)
   - Modern, feature-rich theme
   - Dark mode support
   - Extensive customization options

2. **ReadTheDocs**
   - Classic documentation theme
   - Simple and clean

3. **Bootswatch**
   - Bootstrap-based themes
   - Multiple color schemes

4. **Cinder**
   - Clean and minimal
   - Fast loading

5. **Windmill**
   - Dark theme with sidebar
   - Modern design

## Available Plugins

- **search** - Built-in search functionality
- **minify** - Minify HTML/CSS/JS for production
- **git-revision-date-localized** - Show last modified date
- **git-committers** - Display contributors
- **awesome-pages** - Enhanced navigation
- **mermaid2** - Mermaid diagrams support
- **macros** - Macros and variables
- **pdf-export** - PDF export functionality
- **redirects** - URL redirects
- **print-site** - Print-friendly pages
- **section-index** - Section index pages
- **versioning** - Version management

## Installation Requirements

- Python 3.8 or higher
- pip3

## Usage

After installation:

```bash
# Preview documentation locally
mkdocs serve

# Build static site
mkdocs build

# Deploy to GitHub Pages
mkdocs gh-deploy
```

## Project Structure

```
combo-docs/
├── install_mkdocs/
│   ├── install_mkdocs.sh  # Interactive installation script
│   ├── README.md          # This documentation
│   └── presets/           # Preset configuration files
│       ├── minimal.yml
│       ├── standard.yml
│       └── advanced.yml
├── requirements.txt       # Python dependencies (generated)
├── mkdocs.yml            # MkDocs configuration (generated)
└── docs/                 # Documentation source files (generated)
    ├── index.md
    ├── introduction.md
    └── guide.md
```

**Note:** This README is located in the `install_mkdocs/` folder. All paths are relative to the combo-docs root directory, where the script executes.

## Customization

After running the installation script, you can:

1. Edit `mkdocs.yml` to customize theme colors, features, and plugins
2. Modify files in the `docs/` directory
3. Add custom CSS or JavaScript in `docs/extra/`
4. Configure additional plugins as needed

## Dependencies

The script automatically generates a `requirements.txt` file with all selected dependencies. To install them later:

```bash
pip3 install -r requirements.txt
```

## License

This project is provided as-is for setting up MkDocs documentation projects.

