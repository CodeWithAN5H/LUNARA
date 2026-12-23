/* ==========================================================================
   LUNARA Navigation & Smooth Transition Controller
   ========================================================================== */

window.LunaraNav = (() => {
  const PRIMARY_TABS = new Set(['home', 'explore', 'create', 'saved', 'profile']);
  let currentScreen = 'home';
  let screenHistory = ['home'];

  function switchWithTransition(updateDom) {
    const prefersReduced = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    if (!prefersReduced && typeof document.startViewTransition === 'function') {
      document.startViewTransition(updateDom);
    } else {
      updateDom();
    }
  }

  function navigateTo(screenId, options = {}) {
    if (!screenId || screenId === currentScreen) return;

    const target = document.getElementById(`screen-${screenId}`);
    if (!target) return;

    if (!options.isBack) {
      screenHistory.push(screenId);
    }

    switchWithTransition(() => {
      document.querySelectorAll('.screen').forEach((el) => {
        el.classList.remove('is-active');
      });
      target.classList.add('is-active');
      target.scrollTop = 0;

      // Update bottom nav active state
      const navTarget = PRIMARY_TABS.has(screenId) ? screenId : options.parentTab || currentScreen;
      document.querySelectorAll('.bottom-nav .nav-item').forEach((btn) => {
        const isMatch = btn.dataset.nav === navTarget;
        btn.classList.toggle('is-active', isMatch);
        btn.setAttribute('aria-current', isMatch ? 'page' : 'false');
      });
    });

    currentScreen = screenId;

    // Simulate gentle background loading placeholder on Explore / Voice Library
    if (options.simulateLoad) {
      showBriefSkeleton(options.simulateLoad);
    }
  }

  function goBack() {
    if (screenHistory.length > 1) {
      screenHistory.pop();
      const prev = screenHistory[screenHistory.length - 1];
      navigateTo(prev, { isBack: true });
    } else {
      navigateTo('home', { isBack: true });
    }
  }

  function showBriefSkeleton(containerId) {
    const container = document.getElementById(containerId);
    if (!container) return;
    container.dataset.loading = 'true';
    const skeleton = container.querySelector('.skeleton-wrap');
    const content = container.querySelector('.loaded-wrap');
    if (!skeleton || !content) return;

    skeleton.hidden = false;
    content.hidden = true;
    setTimeout(() => {
      skeleton.hidden = true;
      content.hidden = false;
      container.dataset.loading = 'false';
    }, 340);
  }

  function getCurrentScreen() {
    return currentScreen;
  }

  return {
    navigateTo,
    goBack,
    showBriefSkeleton,
    getCurrentScreen
  };
})();
