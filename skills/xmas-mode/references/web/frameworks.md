# Client mounting

Serve the file as a classic script. It exposes `window.XmasMode` and has no ESM default
export. Adjust the public path for the app's base URL. Choose one pattern.

## Static shell, Vite, Vue, SvelteKit, Astro or Nuxt

For a persistent document, a single tag before the closing body in the HTML shell is enough.
Use the framework's global script configuration when it owns the shell (e.g. Nuxt app.head).
For Astro add `is:inline` to the external script.

```html
<script src="/xmas-mode.js" data-xmas-auto data-intensity="light"></script>
```

If navigation replaces the body (e.g. Astro ClientRouter), load the script once without
auto-init in the head and use the router's lifecycle. For Astro put this in the shared layout.

```html
<script is:inline src="/xmas-mode.js"></script>
<script>
  let handle;
  document.addEventListener('astro:before-swap', () => handle?.destroy());
  document.addEventListener('astro:page-load', () => {
    handle = window.XmasMode.init({ intensity: 'light' });
  });
</script>
```

## Component lifecycle

Load a classic `<script src="/xmas-mode.js"></script>` before the client bundle, without
async or auto-init. Mount once at the root. The following examples use JavaScript.

```jsx
// React
import { useEffect } from 'react';
export default function Christmas() {
  useEffect(() => {
    const handle = window.XmasMode.init({ intensity: 'light' });
    return () => handle.destroy();
  }, []);
  return null;
}
```

```js
// Vue 3 / Nuxt, inside setup
import { onMounted, onBeforeUnmount } from 'vue';
let handle;
onMounted(() => { handle = window.XmasMode.init({ intensity: 'light' }); });
onBeforeUnmount(() => handle?.destroy());
```

```js
// Svelte / SvelteKit, inside the root layout script
import { onMount } from 'svelte';
onMount(() => {
  const handle = window.XmasMode.init({ intensity: 'light' });
  return () => handle.destroy();
});
```

## Next.js

In the root layout or Pages Router's _app, render this client component once.
Next's Script handles loading so omit the separate head tag.

```jsx
'use client';
import Script from 'next/script';
import { useEffect, useState } from 'react';

export default function Christmas() {
  const [ready, setReady] = useState(false);
  useEffect(() => {
    if (!ready) return;
    const handle = window.XmasMode.init({ intensity: 'light' });
    return () => handle.destroy();
  }, [ready]);
  return <Script src="/xmas-mode.js" onReady={() => setReady(true)} />;
}
```

For TypeScript, add the used API to a global declaration file and type any stored handle.

```ts
interface Window {
  XmasMode: {
    init(options?: { intensity?: 'light' | 'medium' | 'heavy' }): {
      destroy(): void;
      refresh(): void;
    };
  };
}
```
