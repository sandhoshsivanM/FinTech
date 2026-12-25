'use client';
import { useEffect, type ReactNode } from 'react';
import { MotionConfig } from 'framer-motion';
import { APP_VERSION, useApp } from '@/lib/store';
import { VaultGate } from './VaultGate';
import { BrandMark } from './BrandMark';
import { Shell } from './Shell';
import { AutoLock } from './AutoLock';
import { ConfirmProvider } from '@khazana/screens/components/Confirm';
import { usePathname, useRouter } from 'next/navigation';
import { ErrorBoundary } from '@khazana/screens/components/ErrorBoundary';
import { onNotificationNavigate } from '@/lib/notify';
import { useNotificationDriver } from '@/lib/useNotificationDriver';
import { installErrorLog } from '@/lib/errorLog';
import { ReloadIfOutdated, UpdateBanner } from './UpdateBanner';
import { MacSmsDriver } from './MacSmsSettings';
import { SyncDriver } from './SyncSettings';

export function AppFrame({ children }: { children: ReactNode }) {
  const pathname = usePathname();
  const router = useRouter();
  const status = useApp((s) => s.status);
  const init = useApp((s) => s.init);
  // `/demo/` only sets this tab's demo flag and reloads (app/demo/page.tsx). It
  // must render without the gate, and must not open a vault: this page load's
  // database is still the real one.
  const demoEntry = /^\/demo\/?$/.test(pathname ?? '');

  useEffect(() => { if (!demoEntry) void init(); }, [init, demoEntry]);

  // Local-only record of uncaught errors for Settings → Report a problem.
  // Installed here, before the vault gate, so a crash on the PIN screen is
  // captured too. It stores sanitized messages and stacks only — never state.
  useEffect(() => installErrorLog(APP_VERSION), []);

  // Tapping a notification. The worker posts rather than navigating, so this
  // routes in place — a hard navigation would re-mount the app, discard the
  // in-memory vault key, and put the PIN screen in front of someone who was
  // already looking at their data.
  useEffect(() => onNotificationNavigate((url) => router.push(url)), [router]);

  // Register the offline service worker (production builds only — it conflicts
  // with the dev/Turbopack HMR pipeline).
  //
  // Only ever under http(s). The desktop wrapper serves from tauri://localhost,
  // where a service-worker fetch of the custom protocol can fail and take the
  // whole screen down with it; the desktop build already ships every asset
  // inside the binary, so a worker there is all risk and no benefit.
  //
  // Existing desktop installs already carry the old worker, and a broken one
  // cannot be relied on to update itself — so unregister rather than merely
  // skipping registration. This is what un-bricks an app that is already
  // showing "This page couldn't load".
  useEffect(() => {
    if (typeof navigator === 'undefined' || !('serviceWorker' in navigator)) return;

    const isWeb = location.protocol === 'http:' || location.protocol === 'https:';
    if (!isWeb || process.env.NODE_ENV !== 'production') {
      void navigator.serviceWorker.getRegistrations?.()
        .then((rs) => Promise.all(rs.map((r) => r.unregister())))
        .catch(() => {});
      return;
    }

    const id = setTimeout(() => navigator.serviceWorker.register('/sw.js').catch(() => {}), 1200);
    return () => clearTimeout(id);
  }, []);

  if (demoEntry) return <>{children}</>;
  if (status === 'loading') {
    // The mark, where the PIN screen will draw it, rather than a word: this is
    // the first thing a home-screen launch paints, and it should read as the
    // app opening, not as a blank page that has yet to load.
    return (
      <div className="min-h-screen grid place-items-center" role="status" aria-label="Opening Khazana">
        <BrandMark size={96} priority />
      </div>
    );
  }
  // `reducedMotion="user"` honours the OS setting for every Framer animation in
  // the tree, so individual components never have to check it themselves.
  if (status !== 'unlocked') {
    return (
      <MotionConfig reducedMotion="user">
        <ReloadIfOutdated />
        <VaultGate />
      </MotionConfig>
    );
  }
  return (
    <MotionConfig reducedMotion="user">
      <ConfirmProvider>
        <AutoLock />
        {/* Mounted inside the unlocked branch only: it reads decrypted records,
            which do not exist until the vault is open. */}
        <NotificationDriver />
        {/* Mac app only, and only once switched on in Settings. */}
        <MacSmsDriver />
        {/* Only once sync is turned on, and only where a folder can be opened. */}
        <SyncDriver />
        <UpdateBanner />
        <Shell>
          {/* Per-route: a screen that throws must not take the shell with it. */}
          <ErrorBoundary resetKey={pathname}>{children}</ErrorBoundary>
        </Shell>
      </ConfirmProvider>
    </MotionConfig>
  );
}

/**
 * Runs the notification scheduler for as long as a window is open.
 *
 * A component rather than a hook call in [AppFrame] because the hook reads
 * decrypted records, and AppFrame renders before the vault is unlocked — hooks
 * cannot be conditional, but a child can be.
 */
function NotificationDriver() {
  useNotificationDriver();
  return null;
}
