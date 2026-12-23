/** Stores the game for offline play. Calls back the first time everything is saved. */
export async function keepOffline(onReady) {
  if (!import.meta.env.PROD || !('serviceWorker' in navigator)) return;
  const firstVisit = !navigator.serviceWorker.controller;
  try {
    const registration = await navigator.serviceWorker.register('./sw.js', { updateViaCache: 'none' });
    checkForUpdates(registration);
    await navigator.serviceWorker.ready;
    if (firstVisit) onReady();
  } catch (error) {
    console.warn('This visit could not be saved for offline play.', error);
  }
}

/** Looks for a new build now and whenever the app comes back. It is used the next time the game opens. */
function checkForUpdates(registration) {
  const check = () => {
    // With no internet this fails, and the saved game carries on.
    if (document.visibilityState === 'visible') registration.update().catch(() => {});
  };
  check();
  document.addEventListener('visibilitychange', check);
}
