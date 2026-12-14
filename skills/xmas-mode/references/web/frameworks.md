# Mounting xmas-mode.js in web frameworks

Mount once, on the client, at the app root. Always clean up on unmount.

## React (Vite, CRA)

```jsx
// src/XmasMode.jsx
import { useEffect } from 'react';
import XmasMode from './lib/xmas-mode.js'; // copied file

export default function XmasModeMount(props) {
  useEffect(() => {
    const xmas = XmasMode.init({ intensity: 'light', ...props });
    return () => xmas.destroy();
  }, []);
  return null;
}
// In App.jsx: <XmasModeMount />
```

## Next.js (App Router)

Put the file in `public/xmas-mode.js` and load it from a client component so it never runs on the server:

```tsx
// app/xmas-mode.tsx
'use client';
import { useEffect } from 'react';

declare global { interface Window { XmasMode?: any } }

export default function XmasMode() {
  useEffect(() => {
    let xmas: any;
    const s = document.createElement('script');
    s.src = '/xmas-mode.js';
    s.onload = () => { xmas = window.XmasMode?.init({ intensity: 'light', lights: 'header' }); };
    document.body.appendChild(s);
    return () => { xmas?.destroy(); s.remove(); };
  }, []);
  return null;
}
// app/layout.tsx: render <XmasMode /> inside <body>.
```

Pages Router: same component, rendered in `pages/_app.tsx`.

## Vue 3 / Nuxt

```vue
<!-- components/XmasMode.client.vue (Nuxt) or XmasMode.vue (Vue) -->
<script setup>
import { onMounted, onBeforeUnmount } from 'vue';
import XmasMode from '~/lib/xmas-mode.js';
let xmas;
onMounted(() => { xmas = XmasMode.init({ intensity: 'light' }); });
onBeforeUnmount(() => xmas && xmas.destroy());
</script>
<template><span hidden /></template>
```

## Svelte / SvelteKit

```svelte
<!-- +layout.svelte -->
<script>
  import { onMount } from 'svelte';
  import XmasMode from '$lib/xmas-mode.js';
  onMount(() => { const xmas = XmasMode.init({ intensity: 'light' }); return () => xmas.destroy(); });
</script>
<slot />
```

## Astro

```astro
<!-- in the base layout -->
<script src="/xmas-mode.js" is:inline data-xmas-auto data-intensity="light"></script>
```

With Astro view transitions, call `window.XmasMode.init()` again on `astro:after-swap`.

## Notes

- The file is UMD: `import XmasMode from './xmas-mode.js'` works in Vite/webpack/Rollup; a plain
  `<script>` exposes `window.XmasMode`.
- Imported on the server (SSR) it returns a no-op handle, so imports never crash a server build.
- Elements rendered later (client routing, lazy content) are picked up by a MutationObserver.
  Call `xmas.refresh()` after a route change if they are not.
- TypeScript: `declare module './lib/xmas-mode.js';` in a `.d.ts` if the project is strict.
