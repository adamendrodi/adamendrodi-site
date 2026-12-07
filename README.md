# adamendrodi.com

The website of Adam Endrődi: home page with the colour-chart paint, credits, and a Journal (blog).

## Check your computer first

Double-click **check-setup.bat**. It checks for Node.js, npm and Git, offers to install what is missing,
then installs the site's packages, builds the site and opens a preview at http://localhost:4321.

## Where things are

| What | File |
| --- | --- |
| Home page text and credits | `src/pages/index.astro` |
| Colours, fonts, layout | `src/styles/site.css` |
| Blog posts (one file each) | `src/content/blog/*.md` |
| Images for posts | `public/images/blog/` |
| Posters, photo, logo | `public/` |
| Blog editor settings | `public/admin/config.yml` |
| Automatic upload to DotRoll | `.github/workflows/deploy.yml` |
| Web server settings (https, cache) | `public/.htaccess` |

## Moving adamendrodi.com from WordPress to this site

### 1. Get the site ready on your computer
1. Run `check-setup.bat` until everything shows **[OK]** and the preview opens.
2. Open your Cycpod post on the old site, copy its text into `src/content/blog/cycpod.md`,
   write a one-line summary in `description:`, set the real `date:`, and change `draft: true` to `draft: false`.
   Copy any pictures from the post into `public/images/blog/` and refer to them as `/images/blog/name.jpg`.

### 2. Put the site on GitHub (free)
1. Make an account at https://github.com.
2. In GitHub Desktop: **File > Add local repository**, pick this folder, choose **create a repository**,
   name it `adamendrodi-site`, then **Publish repository**. It can stay private.
3. From now on: change files, then **Commit** and **Push** in GitHub Desktop.

### 3. Back up the old WordPress site
1. Log in to DotRoll's cPanel. **Files > Backup** (or **Backup Wizard**): download a full backup and keep it.
2. Open **File Manager**, go into `public_html`, make a new folder `old-wordpress`
   and move every WordPress file and folder into it (select all > **Move**).
   Leave `.well-known` and `cgi-bin` where they are if you see them.
   Nothing is deleted, so you can move the files back if you need to.
   From this moment until step 5 finishes, the site shows an empty page, so do steps 3 to 5 in one go.

### 4. Find your FTP details
In cPanel, open **FTP Accounts** and scroll to **Special FTP Accounts**, or use your cPanel login:
- **Server:** the FTP server shown there (usually `ftp.adamendrodi.com` or the server name in DotRoll's welcome e-mail)
- **User name:** your cPanel user name
- **Password:** your cPanel password

### 5. Connect GitHub to DotRoll
1. On github.com open the `adamendrodi-site` repository: **Settings > Secrets and variables > Actions > New repository secret**.
   Add three secrets, exactly with these names:
   - `FTP_SERVER`: the server from step 4 (no `ftp://` in front)
   - `FTP_USERNAME`: the user name
   - `FTP_PASSWORD`: the password
2. Open the **Actions** tab, pick **Publish to DotRoll**, press **Run workflow**.
   After about two minutes a green tick means the site is uploaded to `public_html`.
3. Open https://adamendrodi.com on your computer and phone, and `adamendrodi.com/blog/cycpod`.
4. Send yourself an e-mail both ways. Nothing in the e-mail settings changed, so it should just work.

From now on every **Push** from GitHub Desktop, and every **Publish** in the blog editor, uploads the site by itself.
GitHub's free plan includes far more build time than this site needs.

**If the upload fails (red cross):** open the failed run and read the last lines.
- *Login incorrect*: check the three secrets.
- *Timeout or TLS error*: in `.github/workflows/deploy.yml` change `protocol: ftps` to `protocol: ftp`, commit and push.
- *The page loops or says "too many redirects"*: your hosting has no https certificate yet.
  In cPanel run **SSL/TLS Status > Run AutoSSL**, or ask DotRoll support to switch it on.

### 6. Switch on the blog editor
1. GitHub: **Settings > Developer settings > Personal access tokens > Fine-grained tokens > Generate new token**.
   Repository access: only `adamendrodi-site`. Permission: **Contents: Read and write**. Copy the token.
2. Open `adamendrodi.com/admin`, choose **Sign in with token**, paste it.
3. Write a post, press **Publish**. GitHub builds the site and uploads it; the post is live in about two minutes.
   When the token expires, make a new one the same way.

### 7. Tell Google
1. https://search.google.com/search-console : add `adamendrodi.com` (the DNS TXT record for verification goes in
   cPanel **Zone Editor**, or use the **URL prefix** method with the HTML file option).
2. Submit the sitemap: `https://adamendrodi.com/sitemap-index.xml`.

### 8. Clean up, last
After a few weeks without problems, delete the `old-wordpress` folder and the WordPress database
(cPanel **MySQL Databases**). Keep the backup file from step 3 somewhere safe.

## Upkeep
There is no database or plugin to update. Every change goes through GitHub, which builds the site and uploads it to DotRoll.
The upload only sends files that changed and never touches folders it did not create, so `old-wordpress` and your e-mail are safe.

## Moving away from DotRoll later (optional)
The same repository also works with free static hosts such as Cloudflare Pages
(build command `npm run build`, output folder `dist`). The domain then has to point there,
which at DotRoll means switching the nameservers; copy the MX and TXT (e-mail) records over first.
