# ACM Presentations

Docker-based environment for creating and compiling LaTeX Beamer presentations used by the ACM Javeriana Student Chapter. This project provides a consistent compilation environment with shared themes and fonts, eliminating the need to install LaTeX locally.

## **Prerequisites**

Before using this project, ensure you have the following installed:

- [Docker](https://www.docker.com/) (Required for building and running the compilation environment)
- [Git](https://git-scm.com/) (For cloning the repository)


## **Installation**

### **1. Clone the repository**

```sh
git clone https://github.com/CapituloJaverianoACM/acm-presentations.git
cd acm-presentations
```

### **2. Configure the environment (optional)**

```sh
cp .env.example .env
```

The `.env` file lets you customize the image name and the folder locations (`PRESENTATIONS_DIR`, `SHARED_DIR`, `PDFS_DIR`). Relative paths are resolved from the repository root. If no `.env` exists, the defaults are used.

### **3. Build the Docker image**

```sh
./run.sh build
```
The initial build downloads a minimal TeX Live from CTAN and may take a few minutes. The resulting image is around 540 MB.

### **4. Compile the presentations**

```sh
./run.sh
```

If the image does not exist yet, it is built automatically. This command will automatically compile all presentations containing a `main.tex` file inside the `presentations/` directory.

The generated PDF files will be available in the `pdfs/` directory.

To compile only specific presentations, pass their directory names:

```sh
./run.sh compile graph1
./run.sh compile graph2 template
```

If a name does not match a directory with a `main.tex`, an error is shown, the remaining presentations are still compiled, and the script exits with a non-zero status.

## **Creating a New Presentation**

### **1. Create a new directory**

Inside the `presentations/` directory, create a folder for your presentation by copying the template:

```sh
cp -r template MyPresentation
```

### **2. Write the presentation**

The ACM Beamer theme provides a consistent visual identity including:

- **Title page:** Predefined layout with the ACM logo, title, subtitle, institute, author, and date.
- **Slide layout:** Custom frame titles, decorative blue sidebar, ACM logo, and automatic slide numbering.
- **Typography:** BCLiguria and Montserrat fonts, with serif fonts for mathematical expressions.
- **Color palette:** Predefined ACM colors available throughout the presentation.
- **Code snippets:** Syntax highlighting using the `listings` package.
- **Lists:** Custom styling for ordered and unordered lists.
- **Blocks:** Styled `block` and `alertblock` environments for highlighting definitions, concepts, and important information.
- **Table of contents:** Numbered sections and subsections, with automatic two-column overview slides at the beginning of each subsection.

You can also include standard LaTeX and Beamer elements.

Place any additional images required by your presentation inside its `images/` directory.

For inspiration and examples, explore the existing presentations in the `presentations/` directory. They can serve as a starting point for new presentations, helping you maintain a consistent structure and style.

### **3. Compile the presentation**

```sh
./run.sh compile MyPresentation
```
The generated PDF will be available at:

```text
pdfs/MyPresentation.pdf
```
The output filename is determined by the name of the presentation directory.

## **Shared Resources**

All presentations use the resources located in the `shared/` directory:

- `beamerthemeACM.sty`: Custom ACM Beamer theme.
- `BCLiguria.otf`: Custom font used by the theme.

The Montserrat font is installed in the Docker image from TeX Live.

Changes to shared resources are automatically reflected the next time the presentations are compiled, without rebuilding the Docker image.

## **Updating the Environment**

If you modify the `Dockerfile`, update the LaTeX dependencies, or change the compilation script, rebuild the Docker image:

```sh
./run.sh build
```

There is no need to rebuild the image when modifying:

- LaTeX source files.
- Presentation images.
- Shared fonts.
- The ACM Beamer theme.
- Presentation directories.

Simply run the compilation command again.

## **Troubleshooting**

The image only contains the TeX Live packages the theme and presentations need, to keep it small. If a presentation uses a new LaTeX package and compilation fails with ``File `xyz.sty' not found``, find the TeX Live package that provides it (for example with `tlmgr search --global --file /xyz.sty`, or by searching on [CTAN](https://ctan.org)), add it to the `tlmgr install` list in the `Dockerfile`, and rebuild the image with `./run.sh build`.

If a presentation fails to compile, check the terminal output for LaTeX errors.

## **Uninstall**

To remove the locally built Docker image, run:

```sh
./run.sh clean
```

