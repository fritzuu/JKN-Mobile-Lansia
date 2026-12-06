import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';
import tailwindcss from '@tailwindcss/vite';
import { faskesSyncPlugin } from './viteFaskesSyncPlugin.ts';

export default defineConfig({
  plugins: [react(), tailwindcss(), faskesSyncPlugin()],
  server: {
    host: true,
    port: 5173,
  },
  preview: {
    host: true,
    port: 5173,
  },
  build: {
    rolldownOptions: {
      output: {
        codeSplitting: {
          groups: [
            {
              name: 'vendor-react',
              test: /node_modules\/(react|react-dom|scheduler)/,
            },
            {
              name: 'vendor-lucide',
              test: /node_modules\/lucide-react/,
            },
            {
              name: 'vendor-zod',
              test: /node_modules\/zod/,
            },
          ],
        },
      },
    },
  },
});
