import { defineConfig } from 'astro/config';
import sitemap from '@astrojs/sitemap';

export default defineConfig({
  site: 'https://adamendrodi.com',
  trailingSlash: 'ignore',
  integrations: [sitemap()],
});
