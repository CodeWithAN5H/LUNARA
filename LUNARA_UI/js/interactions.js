/* ==========================================================================
   LUNARA Interactions: Intro, Onboarding, Player, Script Studio & Modals
   ========================================================================== */

window.LunaraInteractions = (() => {
  let toastTimer = null;
  let playerTimer = null;

  function showToast(message) {
    const toast = document.getElementById('toast-banner');
    if (!toast) return;
    toast.textContent = message;
    toast.classList.add('is-visible');
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => {
      toast.classList.remove('is-visible');
    }, 2400);
  }

  /* ------------------------------------------------------------------------
     1. Live Intro Experience
     ------------------------------------------------------------------------ */
  function runIntro(onComplete) {
    const overlay = document.getElementById('intro-overlay');
    const statusText = document.getElementById('intro-status-text');
    const progressFill = document.getElementById('intro-progress-fill');
    const skipBtn = document.getElementById('intro-skip-btn');

    if (!overlay) {
      onComplete?.();
      return;
    }

    overlay.classList.remove('is-hidden');
    requestAnimationFrame(() => overlay.classList.add('is-active'));

    const phases = [
      { text: 'Preparing your quiet space…', width: '28%', delay: 0 },
      { text: 'Loading local library & preferences…', width: '62%', delay: 650 },
      { text: 'Checking narration engines…', width: '88%', delay: 1300 },
      { text: 'Welcome to LUNARA', width: '100%', delay: 1850 }
    ];

    const timers = [];
    let finished = false;

    const finishIntro = () => {
      if (finished) return;
      finished = true;
      timers.forEach(clearTimeout);
      overlay.classList.add('is-hidden');
      onComplete?.();
    };

    phases.forEach((p) => {
      timers.push(setTimeout(() => {
        if (statusText) statusText.textContent = p.text;
        if (progressFill) progressFill.style.width = p.width;
      }, p.delay));
    });

    timers.push(setTimeout(finishIntro, 2450));
    skipBtn?.addEventListener('click', finishIntro, { once: true });
  }

  /* ------------------------------------------------------------------------
     2. Onboarding Flow
     ------------------------------------------------------------------------ */
  function initOnboarding(state, saveState, applyLanguage) {
    const overlay = document.getElementById('onboarding-overlay');
    const slides = Array.from(document.querySelectorAll('.onboarding-slide'));
    const dots = Array.from(document.querySelectorAll('.onboarding-dot'));
    const nextBtn = document.getElementById('onboarding-next');
    const backBtn = document.getElementById('onboarding-back');
    const skipBtn = document.getElementById('onboarding-skip');
    let step = 0;

    function renderStep() {
      slides.forEach((s, i) => s.classList.toggle('is-active', i === step));
      dots.forEach((d, i) => d.classList.toggle('is-active', i === step));
      if (backBtn) backBtn.style.visibility = step === 0 ? 'hidden' : 'visible';
      if (nextBtn) nextBtn.textContent = step === slides.length - 1 ? 'Enter LUNARA' : 'Continue';
    }

    function completeOnboarding() {
      state.onboarded = true;
      saveState();
      overlay?.classList.add('is-hidden');
    }

    nextBtn?.addEventListener('click', () => {
      if (step < slides.length - 1) {
        step += 1;
        renderStep();
      } else {
        completeOnboarding();
      }
    });

    backBtn?.addEventListener('click', () => {
      if (step > 0) {
        step -= 1;
        renderStep();
      }
    });

    skipBtn?.addEventListener('click', completeOnboarding);

    document.querySelectorAll('[data-onboard-lang]').forEach((btn) => {
      btn.addEventListener('click', () => {
        const lang = btn.dataset.onboardLang;
        state.language = lang;
        saveState();
        applyLanguage(lang);
        document.querySelectorAll('[data-onboard-lang]').forEach((b) => {
          b.classList.toggle('is-active', b.dataset.onboardLang === lang);
        });
      });
    });

    document.querySelectorAll('[data-onboard-goal]').forEach((btn) => {
      btn.addEventListener('click', () => {
        btn.classList.toggle('is-active');
      });
    });

    renderStep();
    return {
      open: () => {
        step = 0;
        renderStep();
        overlay?.classList.remove('is-hidden');
      }
    };
  }

  /* ------------------------------------------------------------------------
     3. Meditation Player & Exit Confirmation
     ------------------------------------------------------------------------ */
  function createPlayerController(state, saveState, renderAll) {
    const overlay = document.getElementById('player-overlay');
    const miniPlayer = document.getElementById('mini-player');
    const exitDialog = document.getElementById('exit-player-dialog');

    let activeSession = null;
    let isPlaying = false;
    let elapsedSec = 0;
    let totalSec = 600;
    let quietMode = false;

    function formatTime(sec) {
      const m = Math.floor(sec / 60);
      const s = Math.floor(sec % 60);
      return `${String(m).padStart(2, '0')}:${String(s).padStart(2, '0')}`;
    }

    function updatePlayerUI() {
      if (!activeSession) return;
      const pct = Math.min(100, Math.round((elapsedSec / totalSec) * 100));

      document.getElementById('player-title').textContent =
        state.language === 'hi' && activeSession.titleHi ? activeSession.titleHi : activeSession.title;
      document.getElementById('player-subtitle').textContent = activeSession.description || activeSession.ambience;
      document.getElementById('player-bg').src = activeSession.bg || 'assets/backgrounds/midnight-dreamscape.svg';
      document.getElementById('player-elapsed').textContent = formatTime(elapsedSec);
      document.getElementById('player-total').textContent = formatTime(totalSec);
      document.getElementById('player-seek').value = pct;

      const lines = activeSession.narrationLines || ['Breathe slowly and rest in this quiet moment.'];
      const lineIdx = Math.min(lines.length - 1, Math.floor((elapsedSec / totalSec) * lines.length));
      document.getElementById('player-narration-caption').textContent = `"${lines[lineIdx]}"`;

      const playIcon = document.getElementById('player-play-icon');
      const miniPlayBtn = document.getElementById('mini-play-btn');
      if (playIcon) {
        playIcon.innerHTML = isPlaying
          ? '<rect x="6" y="5" width="4" height="14" rx="1"></rect><rect x="14" y="5" width="4" height="14" rx="1"></rect>'
          : '<polygon points="7,5 19,12 7,19"></polygon>';
      }
      if (miniPlayBtn) {
        miniPlayBtn.textContent = isPlaying ? 'Pause' : 'Play';
      }

      overlay?.classList.toggle('is-playing', isPlaying);
      overlay?.classList.toggle('is-quiet', quietMode && isPlaying);

      // Update mini player
      document.getElementById('mini-title').textContent = activeSession.title;
      document.getElementById('mini-meta').textContent = `${activeSession.category} · ${formatTime(totalSec - elapsedSec)} left`;
      document.getElementById('mini-thumb').src = activeSession.bg || 'assets/backgrounds/midnight-dreamscape.svg';

      // Save toggle button state
      const isSaved = state.savedIds.includes(activeSession.id);
      const saveBtn = document.getElementById('player-save-btn');
      if (saveBtn) {
        saveBtn.setAttribute('aria-pressed', String(isSaved));
        saveBtn.title = isSaved ? 'Saved' : 'Save session';
      }
    }

    function startTicking() {
      clearInterval(playerTimer);
      playerTimer = setInterval(() => {
        if (!isPlaying) return;
        elapsedSec += 1;
        if (elapsedSec >= totalSec) {
          elapsedSec = totalSec;
          isPlaying = false;
          clearInterval(playerTimer);
          state.stats.minutes += Math.round(totalSec / 60);
          state.stats.sessions += 1;
          saveState();
          renderAll();
          showToast('Session complete. Take your time.');
        }
        updatePlayerUI();
      }, 1000);
    }

    function openSession(session) {
      activeSession = session;
      totalSec = (session.durationMin || 10) * 60;
      elapsedSec = session.progressPct ? Math.round((session.progressPct / 100) * totalSec) : 0;
      isPlaying = true;
      quietMode = true;
      state.lastSessionId = session.id;
      saveState();

      miniPlayer?.classList.remove('is-visible');
      overlay?.classList.add('is-open');
      updatePlayerUI();
      startTicking();
    }

    function togglePlay() {
      if (!activeSession) return;
      isPlaying = !isPlaying;
      if (isPlaying) startTicking();
      updatePlayerUI();
    }

    function minimize() {
      overlay?.classList.remove('is-open');
      if (activeSession) {
        miniPlayer?.classList.add('is-visible');
      }
    }

    function requestExit() {
      if (isPlaying || elapsedSec > 5) {
        exitDialog?.showModal();
      } else {
        closeCompletely();
      }
    }

    function closeCompletely() {
      isPlaying = false;
      clearInterval(playerTimer);
      overlay?.classList.remove('is-open');
      miniPlayer?.classList.remove('is-visible');
      activeSession = null;
    }

    // Bind player controls
    document.getElementById('player-play-btn')?.addEventListener('click', togglePlay);
    document.getElementById('mini-play-btn')?.addEventListener('click', (e) => {
      e.stopPropagation();
      togglePlay();
    });
    miniPlayer?.addEventListener('click', () => {
      miniPlayer.classList.remove('is-visible');
      overlay?.classList.add('is-open');
    });

    document.getElementById('player-minimize-btn')?.addEventListener('click', minimize);
    document.getElementById('player-close-btn')?.addEventListener('click', requestExit);
    document.getElementById('player-quiet-btn')?.addEventListener('click', () => {
      quietMode = !quietMode;
      updatePlayerUI();
      showToast(quietMode ? 'Quiet interface enabled' : 'Full controls visible');
    });

    document.getElementById('player-rewind-btn')?.addEventListener('click', () => {
      elapsedSec = Math.max(0, elapsedSec - 15);
      updatePlayerUI();
    });
    document.getElementById('player-forward-btn')?.addEventListener('click', () => {
      elapsedSec = Math.min(totalSec, elapsedSec + 15);
      updatePlayerUI();
    });
    document.getElementById('player-seek')?.addEventListener('input', (e) => {
      elapsedSec = Math.round((Number(e.target.value) / 100) * totalSec);
      updatePlayerUI();
    });

    document.getElementById('player-save-btn')?.addEventListener('click', () => {
      if (!activeSession) return;
      const idx = state.savedIds.indexOf(activeSession.id);
      if (idx >= 0) {
        state.savedIds.splice(idx, 1);
        showToast('Removed from Saved');
      } else {
        state.savedIds.push(activeSession.id);
        showToast('Saved to your library');
      }
      saveState();
      updatePlayerUI();
      renderAll();
    });

    exitDialog?.addEventListener('close', () => {
      if (exitDialog.returnValue === 'leave') {
        closeCompletely();
      }
      exitDialog.returnValue = '';
    });

    return { openSession };
  }

  /* ------------------------------------------------------------------------
     4. Script Studio Parser & Timeline Segment Editor
     ------------------------------------------------------------------------ */
  function parseScriptToSegments(rawText) {
    const lines = rawText.split(/\r?\n/).map((l) => l.trim()).filter(Boolean);
    return lines.map((line, index) => {
      const tagMatch = line.match(/^\[(PAUSE|BREATHE|WAIT|REPEAT|SOUND|SPEED)\s*:\s*([^\]]+)\]$/i);
      if (tagMatch) {
        const tag = tagMatch[1].toUpperCase();
        const value = tagMatch[2].trim();
        let type = 'cue';
        if (tag === 'PAUSE' || tag === 'WAIT') type = 'pause';
        else if (tag === 'BREATHE') type = 'breathe';
        else if (tag === 'SOUND') type = 'sound';
        return {
          id: `seg-${index}-${Date.now()}`,
          type,
          tag,
          value,
          text: line
        };
      }
      return {
        id: `seg-${index}-${Date.now()}`,
        type: 'narration',
        tag: 'NARRATE',
        value: `${Math.max(4, Math.ceil(line.split(/\s+/).length / 2.2))}s`,
        text: line
      };
    });
  }

  function serializeSegmentsToScript(segments) {
    return segments.map((seg) => {
      if (seg.type === 'narration') return seg.text;
      return `[${seg.tag}: ${seg.value}]`;
    }).join('\n');
  }

  /* ------------------------------------------------------------------------
     5. Native Dialog Light-Dismiss Fallback (Modern Web Guidance)
     ------------------------------------------------------------------------ */
  function setupDialogFallbacks() {
    if (!('closedBy' in HTMLDialogElement.prototype)) {
      const outside = (e, dialog) => {
        const r = dialog.getBoundingClientRect();
        return e.clientX < r.left || e.clientX > r.right || e.clientY < r.top || e.clientY > r.bottom;
      };
      for (const dialog of document.querySelectorAll('dialog[closedby="any"]')) {
        let pressedOutside = false;
        dialog.addEventListener('pointerdown', (e) => {
          pressedOutside = outside(e, dialog);
        });
        dialog.addEventListener('pointerup', (e) => {
          if (pressedOutside && outside(e, dialog)) dialog.close();
        });
      }
    }
  }

  return {
    showToast,
    runIntro,
    initOnboarding,
    createPlayerController,
    parseScriptToSegments,
    serializeSegmentsToScript,
    setupDialogFallbacks
  };
})();
