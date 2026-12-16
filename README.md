# Cenik Lab Website

Website for the Cenik Lab at the University of Texas at Austin, built using the Chirpy Jekyll Theme.

## Local development

Use Ruby 3.4 with Bundler and Node.js 24 with npm. From the repository root,
install the dependencies and build the JavaScript before starting Jekyll.

```sh
bundle install
npm ci
npm run build
bundle exec jekyll serve
```

Open http://localhost:4000. Run `npm run build` again after editing `_javascript`.
On Windows, use `npm run build-win` in place of `npm run build`.

Alternatively, reopen this repository in a VS Code [development container](.devcontainer).
The container installs dependencies and builds the JavaScript on creation.
Run `bash tools/run` inside the container to serve the site with live reload.

### Test the production build

After installing the dependencies, run the same checks as GitHub Actions from
Bash or WSL.

```sh
bash tools/test
```

This rebuilds the JavaScript and generates `_site` with strict YAML front matter
checking. It checks publication metadata, DOI uniqueness, and the order,
numbering and links on both publication pages. It also checks local files,
images and anchor targets across the generated HTML without requesting external URLs.

The [validator](tools/check-site.rb) reports six existing image paths and one
duplicate DOI as warnings. Remove the corresponding exception when fixing each
issue. New failures stop the build before GitHub Pages receives an artifact.

## Updating the site
`_posts` includes markdown files representing small pieces of news. These are currently displayed on the Updates page.

`_alumni`, `_collaborators`, `_team`, `_research`, and `_publications` are site collections that keep track of data in markdown files similar to `_posts`

`_posts2` is a list of example posts that came with the theme. They are not deployed, but are simply in the repo for reference.

### Selected publications
Give each file in `_publications` one category in its YAML front matter. Use
`categories: [Featured]`, `categories: [Translation Control]`, `categories: [Computational]`,
or `categories: [Collaborative Publications]`. Keep the brackets so Jekyll treats
multiword names as one category.

The [publications layout](_layouts/publications.html) lists papers in reverse
filename order within each section and numbers them continuously across sections.

### Modifying layouts
`_layouts` control the actual templates that match up to each page. Here's an example of a newly added layout

```yaml
---
# when adding a new layout, you probably want to extend upon the page layout
layout: page 

# The theme does some weird refactoring to images. If it causes you problems, you can turn it off.
refactor: false

# By default, the content of the page sits in the middle, with a list of recently updated posts displayed on the right. If you set fullwidth to true, the content of the page will fill up the whole width.
fullwidth: true
---
```

### Modifying tabs
Tabs are controlled using the `_tabs` collection. The Chirpy theme did not originally support have nested subtabs, so this feature was implemented. Here's an example of a tab definition.

```yaml
---
# this represents the layout in _layouts to show for this page
layout: publications 

# this is the font awesome icon that shows in the sidebar
icon: fas fa-book-open 

# this is the ordering in the sidebar
order: 2 

# If a tab has subtabs define them here
# You must use the exact title of the subtab
sub_pages:
    - Selected Publications
    - Pubmed 
    - Google Scholar
---
```

Define each subtab in a seperate md file. In the subtab, you'll want to do some additional configuration. Let's look at the Pubmed subtab.

```yaml
---
# this ensures that the theme doesn't render this as a top level tab
hidden: true 

# order here doesn't really mean anything, but jekyll will complain if we don't specify an order here
order: -1 

# Title to display for the subtab. This must match with the listing in the sub_pages of the tab this is under.
title: Pubmed 

# Optionally, if you want the tab to link to an external site, add a link property
link: https://pubmed.ncbi.nlm.nih.gov/?term=cenik+c+NOT+thiebault&sort=date
---
```

### Customizing the Site Theme
`_sass` contains styling for the site. If you want to modify or add CSS rules, look here. There are global color variables you can modify to quickly change the look and feel of the site. Try to modify these instead of adding new styling rules when possible. For example, an excerpt from [the light theme color scheme](_sass/colors/light-typography.scss) that was customized:
```scss
/* Sidebar */
--sidebar-bg: radial-gradient(circle, #1b65b0 0%, #1f59cc 100%);
--sidebar-muted-color: whitesmoke;
--sidebar-active-color: white;
--sidebar-hover-bg: rgba(227, 227, 227, 0.208);
```

`_javascript` contains some small bits of JS that initialize parts of the site. For example, I added a masonry grid plugin that needed to be initialized here. If you update these in development you'll need to run an `npm run build` to see your changes.

### Updates Page Shennanigans
This theme originally displayed the posts collection, along with pagination, on the homepage. We wanted to move displaying this collection, along with pagination, to another tab. To get this to work with Jekyll's built in pagination, a lot of things had to be changed.

- Changing some settings in config.yml:
```yaml
paginate: 10
paginate_path: "/lab_updates/page:num/"
paginate_root: "/lab_updates" # this is not used by the paginate plugin but custom defined for use in this project
```
- Creating a dummy "Updates" tab that actually links to "/lab_updates"
- Creating a simple [lab_updates/index.html](lab_updates/index.html) page so Jekyll recognizes it as a valid place to inject pagination information.


In addition to these changes, hardcoded parts of the theme templates that make checks to do something if the `page.layout == 'home'` also had to be modified. Not all of these were changed, and depending on how the site is updated, more of these hardcoded values might need changing. Of special note is the [_includes/js-selector.html](_includes/js-selector.html) file, which decides to load certain pieces of important initialization code depending on which page the user is on.

### How to add pictures to the Lab Life page
Previously, new images were added by adding markup to the [lab_life.md](_tabs/lab_life.md) file. Now, the images are displayed in a carousel. To add images to this carousel, prepend them to the list of objects in the front matter of [lab_life.md](_tabs/lab_life.md). For example:

```yaml
images:
  - src: "/img/lab_life/2023/ian_paper.jpg" # path to image
    caption: "We celebrated Ian's Genome Biology paper playing Secret Hitler!" # caption corresponding to image
  - src: "/img/lab_life/2022/ceniklab_hike_oct_18_2022.jpg"
    caption: "We opened the hiking season with the San Gabriel Trail."
...
```
The actual markdown contents of the file do not do anything anymore, and are kept for reference only.

## Deploying the site
The [GitHub Actions workflow](.github/workflows/pages-deploy.yml) builds and
checks pull requests to `master` and `main` without deploying them. Pushes to
those branches and manual workflow runs deploy the checked artifact to
GitHub Pages. Changes limited to `README.md`, `.gitignore` and `LICENSE` skip
deployment on push.

---


## Theme Documentation

To explore usage, development, and upgrade guide of the project, please refer to
the [Wiki][wiki].


[jekyllrb]: https://jekyllrb.com/
[bootstrap]: https://getbootstrap.com/
[icons]: https://fontawesome.com/
[image]: https://www.clipartmax.com/middle/m2i8b1m2K9Z5m2K9_ant-clipart-childrens-ant-cute/
[demo]: https://cotes2020.github.io/chirpy-demo/
[wiki]: https://github.com/cotes2020/jekyll-theme-chirpy/wiki
[contribute-guide]: https://github.com/cotes2020/jekyll-theme-chirpy/blob/master/.github/CONTRIBUTING.md
[contributors]: https://github.com/cotes2020/jekyll-theme-chirpy/graphs/contributors
[lib]: https://github.com/cotes2020/chirpy-static-assets
[jetbrains]: https://www.jetbrains.com/?from=jekyll-theme-chirpy
[donation]: https://sponsor.cotes.page/
[mit]: https://github.com/cotes2020/jekyll-theme-chirpy/blob/master/LICENSE



