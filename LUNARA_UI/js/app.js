/* ==========================================================================
   LUNARA Application Bootstrap & State Management
   ========================================================================== */

document.addEventListener('DOMContentLoaded', () => {
  const DATA = window.LUNARA_DATA;
  const UI = window.LunaraInteractions;
  const NAV = window.LunaraNav;

  const STORAGE_KEY = 'lunara_prototype_state_v1';
  const defaultState = {
    onboarded: false,
    language: 'en',
    theme: 'midnight',
    mood: 'calm',
    activeCategory: 'all',
    searchQuery: '',
    savedIds: ['midnight-lake-drift', 'calm-ocean-presence'],
    favAffirmationIds: ['aff-1'],
    personalAffirmations: [],
    gratitudeNotes: [
      { id: 'g-1', text: 'Quiet tea before anyone else woke up.', date: 'Today' }
    ],
    customSessions: [],
    importedScripts: [],
    downloadedVoiceIds: ['v-system-en', 'v-aanya-en', 'v-aarav-hi'],
    selectedVoiceId: 'v-aanya-en',
    savedTab: 'meditations',
    voiceFilter: 'all',
    remindersEnabled: true,
    narrationSpeed: '0.9x',
    lastSessionId: 'midnight-lake-drift',
    stats: { minutes: 84, sessions: 7, streakDays: 4 }
  };

  let state = loadState();
  let scriptSegments = UI.parseScriptToSegments(DATA.sampleScript);
  let selectedSegmentId = null;

  function loadState() {
    try {
      const raw = localStorage.getItem(STORAGE_KEY);
      return raw ? { ...defaultState, ...JSON.parse(raw) } : { ...defaultState };
    } catch {
      return { ...defaultState };
    }
  }

  function saveState() {
    try {
      localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
    } catch {
      // Ignore storage quota errors in private browsing
    }
  }

  function applyTheme(theme) {
    if (theme === 'dawn') {
      document.documentElement.setAttribute('data-theme', 'dawn');
    } else {
      document.documentElement.removeAttribute('data-theme');
    }
  }

  function applyLanguage(lang) {
    const dict = DATA.i18n[lang] || DATA.i18n.en;
    const hour = new Date().getHours();
    const greetingKey = hour < 12 ? 'greetingMorning' : hour < 17 ? 'greetingAfternoon' : 'greetingEvening';

    const setTxt = (id, txt) => {
      const el = document.getElementById(id);
      if (el && txt) el.textContent = txt;
    };

    setTxt('home-greeting', dict[greetingKey]);
    setTxt('home-subtitle', dict.greetingSubtitle);
    setTxt('home-mood-prompt', dict.moodPrompt);
    setTxt('home-rec-label', dict.recommendedLabel);
    setTxt('home-continue-label', dict.continueLabel);
    setTxt('home-affirmation-label', dict.dailyAffirmationLabel);
    setTxt('home-breathe-label', dict.quickBreatheLabel);
    setTxt('explore-screen-title', dict.exploreTitle);
    setTxt('create-screen-title', dict.createTitle);
    setTxt('saved-screen-title', dict.savedTitle);
    setTxt('profile-screen-title', dict.profileTitle);

    document.querySelectorAll('.bottom-nav .nav-item').forEach((btn) => {
      const key = btn.dataset.i18nNav;
      const span = btn.querySelector('span');
      if (key && span && dict[key]) span.textContent = dict[key];
    });
  }

  const player = UI.createPlayerController(state, saveState, renderAll);

  /* ------------------------------------------------------------------------
     Render Functions
     ------------------------------------------------------------------------ */
  function renderMoods() {
    const row = document.getElementById('home-mood-row');
    if (!row) return;
    row.innerHTML = DATA.moods.map((m) => {
      const label = state.language === 'hi' ? m.hi : m.en;
      const active = state.mood === m.id ? 'is-active' : '';
      return `
        <button type="button" class="mood-pill ${active}" data-mood="${m.id}">
          <span class="mood-glyph" aria-hidden="true">${m.glyph}</span>
          <span>${label}</span>
        </button>
      `;
    }).join('');

    row.querySelectorAll('.mood-pill').forEach((btn) => {
      btn.addEventListener('click', () => {
        state.mood = btn.dataset.mood;
        saveState();
        renderMoods();
        UI.showToast('Check-in noted. Tailoring calm suggestions.');
      });
    });
  }

  function renderHome() {
    const allSessions = [...DATA.sessions, ...state.customSessions];
    const continueSession = allSessions.find((s) => s.id === state.lastSessionId) || DATA.sessions[0];

    const continueEl = document.getElementById('home-continue-card');
    if (continueEl && continueSession) {
      continueEl.innerHTML = `
        <div class="session-thumb">
          <img src="${continueSession.bg}" alt="">
        </div>
        <div class="session-info">
          <div class="session-title">${state.language === 'hi' && continueSession.titleHi ? continueSession.titleHi : continueSession.title}</div>
          <div class="session-meta">
            <span>${continueSession.durationMin} min</span>
            <span>·</span>
            <span>${continueSession.progressPct || 15}% complete</span>
          </div>
          <div style="margin-top:8px;height:3px;border-radius:99px;background:rgba(169,189,245,0.16);overflow:hidden;">
            <div style="width:${continueSession.progressPct || 15}%;height:100%;background:var(--accent-primary);"></div>
          </div>
        </div>
        <span class="badge">Resume</span>
      `;
      continueEl.onclick = () => player.openSession(continueSession);
    }

    // Daily affirmation
    const aff = DATA.affirmations[0];
    const affTextEl = document.getElementById('home-daily-affirmation');
    if (affTextEl && aff) {
      affTextEl.textContent = state.language === 'hi' ? aff.hi : aff.en;
    }

    // Visualization horizontal strip
    const visRow = document.getElementById('home-vis-scroll');
    if (visRow) {
      visRow.innerHTML = DATA.visualizations.slice(0, 3).map((v) => `
        <button type="button" class="vis-card" data-vis-id="${v.id}">
          <div class="vis-card-media">
            <img src="${v.bg}" alt="">
          </div>
          <div class="vis-card-body">
            <span class="eyebrow" style="font-size:0.64rem;">${v.type}</span>
            <div style="font-size:0.88rem;font-weight:600;margin-top:4px;color:var(--text-primary);">${v.title}</div>
            <div style="font-size:0.75rem;color:var(--text-secondary);margin-top:4px;">${v.durationMin} min</div>
          </div>
        </button>
      `).join('');

      visRow.querySelectorAll('.vis-card').forEach((card) => {
        card.addEventListener('click', () => {
          const vis = DATA.visualizations.find((x) => x.id === card.dataset.visId);
          if (vis) openVisualizationDetail(vis);
        });
      });
    }

    // Recently played
    const recentEl = document.getElementById('home-recent-list');
    if (recentEl) {
      recentEl.innerHTML = DATA.sessions.slice(1, 4).map((s) => renderSessionCardHtml(s)).join('');
      bindSessionCards(recentEl);
    }

    // Subtle progress
    const statsEl = document.getElementById('home-progress-summary');
    if (statsEl) {
      statsEl.textContent = `${state.stats.minutes} mindful min · ${state.stats.sessions} sessions · ${state.stats.streakDays} quiet days`;
    }
  }

  function renderSessionCardHtml(s) {
    const title = state.language === 'hi' && s.titleHi ? s.titleHi : s.title;
    return `
      <button type="button" class="session-card" data-session-id="${s.id}" style="width:100%;text-align:left;">
        <div class="session-thumb">
          <img src="${s.bg}" alt="">
        </div>
        <div class="session-info">
          <div class="session-title">${title}</div>
          <div class="session-meta">
            <span>${s.category}</span>
            <span>·</span>
            <span>${s.durationMin} min</span>
          </div>
          <div style="font-size:0.74rem;color:var(--text-muted);margin-top:2px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;">
            ${s.ambience}
          </div>
        </div>
        <span class="icon-btn" aria-hidden="true" style="width:34px;height:34px;">
          <svg viewBox="0 0 24 24" fill="currentColor"><polygon points="8,5 19,12 8,19"></polygon></svg>
        </span>
      </button>
    `;
  }

  function bindSessionCards(container) {
    const allSessions = [...DATA.sessions, ...state.customSessions];
    container.querySelectorAll('[data-session-id]').forEach((card) => {
      card.addEventListener('click', () => {
        const s = allSessions.find((item) => item.id === card.dataset.sessionId);
        if (s) player.openSession(s);
      });
    });
  }

  function renderExplore() {
    const catRow = document.getElementById('explore-categories');
    if (catRow) {
      catRow.innerHTML = DATA.categories.map((c) => {
        const label = state.language === 'hi' ? c.hi : c.en;
        const active = state.activeCategory === c.id ? 'is-active' : '';
        return `<button type="button" class="chip ${active}" data-cat="${c.id}">${label}</button>`;
      }).join('');

      catRow.querySelectorAll('.chip').forEach((btn) => {
        btn.addEventListener('click', () => {
          state.activeCategory = btn.dataset.cat;
          renderExplore();
        });
      });
    }

    const listEl = document.getElementById('explore-session-list');
    if (listEl) {
      const q = state.searchQuery.trim().toLowerCase();
      const filtered = DATA.sessions.filter((s) => {
        const catOk = state.activeCategory === 'all' || s.category === state.activeCategory;
        const qOk = !q || s.title.toLowerCase().includes(q) || s.category.toLowerCase().includes(q) || s.description.toLowerCase().includes(q);
        return catOk && qOk;
      });

      if (filtered.length === 0) {
        listEl.innerHTML = `
          <div class="surface-card" style="text-align:center;padding:28px 16px;">
            <p class="muted" style="font-size:0.9rem;">No sessions match "${state.searchQuery}".</p>
            <button type="button" class="btn btn-secondary btn-sm" id="clear-explore-filter" style="margin-top:12px;">Reset filters</button>
          </div>
        `;
        document.getElementById('clear-explore-filter')?.addEventListener('click', () => {
          state.activeCategory = 'all';
          state.searchQuery = '';
          const input = document.getElementById('explore-search-input');
          if (input) input.value = '';
          renderExplore();
        });
      } else {
        listEl.innerHTML = filtered.map((s) => renderSessionCardHtml(s)).join('');
        bindSessionCards(listEl);
      }
    }
  }

  /* ------------------------------------------------------------------------
     Script Studio Rendering & Editing
     ------------------------------------------------------------------------ */
  function renderScriptTimeline() {
    const timelineEl = document.getElementById('studio-timeline-list');
    if (!timelineEl) return;

    timelineEl.innerHTML = scriptSegments.map((seg, idx) => {
      const selected = seg.id === selectedSegmentId ? 'is-selected' : '';
      const typeClass = `type-${seg.type}`;
      return `
        <div class="timeline-segment ${selected}" data-seg-id="${seg.id}">
          <span class="timeline-type-pill ${typeClass}">${seg.tag}</span>
          <div style="flex:1;min-width:0;">
            <div style="font-size:0.84rem;color:var(--text-primary);line-height:1.45;">
              ${seg.type === 'narration' ? seg.text : `${seg.tag} · ${seg.value}`}
            </div>
            <div style="font-size:0.72rem;color:var(--text-muted);margin-top:3px;">
              Segment ${idx + 1} · Est. ${seg.value}
            </div>
          </div>
          <button type="button" class="btn btn-ghost btn-sm" data-edit-seg="${seg.id}">Edit</button>
        </div>
      `;
    }).join('');

    timelineEl.querySelectorAll('[data-edit-seg]').forEach((btn) => {
      btn.addEventListener('click', () => {
        selectedSegmentId = btn.dataset.editSeg;
        openSegmentEditor(selectedSegmentId);
        renderScriptTimeline();
      });
    });
  }

  function openSegmentEditor(segId) {
    const seg = scriptSegments.find((s) => s.id === segId);
    const dialog = document.getElementById('segment-editor-dialog');
    if (!seg || !dialog) return;

    document.getElementById('seg-edit-tag').textContent = seg.tag;
    const textInput = document.getElementById('seg-edit-text');
    const valInput = document.getElementById('seg-edit-value');
    textInput.value = seg.type === 'narration' ? seg.text : '';
    textInput.disabled = seg.type !== 'narration';
    valInput.value = seg.value;

    dialog.showModal();
  }

  /* ------------------------------------------------------------------------
     Visualization & Affirmations Sub-Screens
     ------------------------------------------------------------------------ */
  function renderVisualizations() {
    const list = document.getElementById('vis-library-list');
    if (!list) return;
    list.innerHTML = DATA.visualizations.map((v) => `
      <button type="button" class="hero-card" data-vis-open="${v.id}" style="min-height:164px;text-align:left;width:100%;">
        <img class="hero-card-bg" src="${v.bg}" alt="">
        <div class="hero-card-scrim"></div>
        <div class="hero-card-content">
          <span class="badge badge-lavender">${v.type}</span>
          <h3 class="font-display" style="font-size:1.35rem;margin-top:6px;">${v.title}</h3>
          <p style="font-size:0.8rem;color:var(--text-secondary);margin-top:4px;">${v.prompt}</p>
        </div>
      </button>
    `).join('');

    list.querySelectorAll('[data-vis-open]').forEach((btn) => {
      btn.addEventListener('click', () => {
        const v = DATA.visualizations.find((item) => item.id === btn.dataset.visOpen);
        if (v) openVisualizationDetail(v);
      });
    });
  }

  function openVisualizationDetail(v) {
    NAV.navigateTo('visualization', { parentTab: 'explore' });
    const stage = document.getElementById('vis-active-stage');
    if (stage) {
      stage.innerHTML = `
        <div class="hero-card" style="min-height:220px;">
          <img class="hero-card-bg" src="${v.bg}" alt="">
          <div class="hero-card-scrim"></div>
          <div class="hero-card-content">
            <span class="badge badge-lavender">${v.type}</span>
            <h2 class="font-display" style="font-size:1.65rem;margin-top:6px;">${v.title}</h2>
            <p style="font-size:0.85rem;color:var(--text-secondary);margin-top:6px;">${v.prompt}</p>
            <button type="button" class="btn btn-primary btn-sm" id="start-vis-session" style="margin-top:14px;">Begin ${v.durationMin} min visualization</button>
          </div>
        </div>
      `;
      document.getElementById('start-vis-session')?.addEventListener('click', () => {
        player.openSession({
          id: v.id,
          title: v.title,
          category: 'Visualization',
          durationMin: v.durationMin,
          bg: v.bg,
          ambience: 'Deep Dreamscape Horizon',
          description: v.prompt,
          narrationLines: [v.prompt, 'Stay with the feeling as if it is already quietly true.']
        });
      });
    }
  }

  function renderAffirmations() {
    const listEl = document.getElementById('affirmations-list');
    const allAff = [...state.personalAffirmations, ...DATA.affirmations];
    if (listEl) {
      listEl.innerHTML = allAff.map((a) => {
        const isFav = state.favAffirmationIds.includes(a.id);
        const text = state.language === 'hi' && a.hi ? a.hi : a.en;
        return `
          <div class="surface-card" style="display:flex;justify-content:space-between;align-items:flex-start;gap:12px;">
            <div>
              <span class="eyebrow" style="font-size:0.65rem;">${a.collection || 'Personal'}</span>
              <p class="font-display" style="font-size:1.18rem;line-height:1.4;margin-top:4px;">"${text}"</p>
            </div>
            <button type="button" class="icon-btn" data-fav-aff="${a.id}" aria-pressed="${isFav}" aria-label="Favourite affirmation">
              <svg viewBox="0 0 24 24" fill="${isFav ? 'currentColor' : 'none'}" stroke="currentColor" stroke-width="1.8">
                <path d="M12 20.5s-7-4.5-7-10a4.2 4.2 0 0 1 7-3.1A4.2 4.2 0 0 1 19 10.5c0 5.5-7 10-7 10z"/>
              </svg>
            </button>
          </div>
        `;
      }).join('');

      listEl.querySelectorAll('[data-fav-aff]').forEach((btn) => {
        btn.addEventListener('click', () => {
          const id = btn.dataset.favAff;
          const idx = state.favAffirmationIds.indexOf(id);
          if (idx >= 0) state.favAffirmationIds.splice(idx, 1);
          else state.favAffirmationIds.push(id);
          saveState();
          renderAffirmations();
          renderSaved();
        });
      });
    }

    const gratList = document.getElementById('gratitude-list');
    if (gratList) {
      gratList.innerHTML = state.gratitudeNotes.map((g) => `
        <div class="surface-card" style="padding:12px 14px;">
          <div style="font-size:0.86rem;color:var(--text-primary);">${g.text}</div>
          <div style="font-size:0.72rem;color:var(--text-muted);margin-top:4px;">${g.date}</div>
        </div>
      `).join('');
    }
  }

  /* ------------------------------------------------------------------------
     Voice Library
     ------------------------------------------------------------------------ */
  function renderVoices() {
    const list = document.getElementById('voice-library-list');
    if (!list) return;

    const voices = DATA.voices.filter((v) => state.voiceFilter === 'all' || v.language.toLowerCase() === state.voiceFilter);
    list.innerHTML = voices.map((v) => {
      const isDownloaded = state.downloadedVoiceIds.includes(v.id);
      const isSelected = state.selectedVoiceId === v.id;
      return `
        <div class="surface-card" style="display:flex;flex-direction:column;gap:10px;">
          <div style="display:flex;justify-content:space-between;align-items:flex-start;gap:10px;">
            <div>
              <div style="font-weight:600;font-size:0.95rem;">${v.name}</div>
              <div style="font-size:0.76rem;color:var(--text-secondary);margin-top:2px;">
                ${v.provider} · ${v.language} · ${v.style}
              </div>
            </div>
            <span class="badge ${isDownloaded ? 'badge-teal' : ''}">
              ${isDownloaded ? (v.offline ? 'Offline Ready' : 'Ready') : v.size}
            </span>
          </div>
          <p style="font-size:0.78rem;color:var(--text-muted);font-style:italic;">"${v.sample}"</p>
          <div style="display:flex;gap:8px;flex-wrap:wrap;">
            <button type="button" class="btn btn-secondary btn-sm" data-preview-voice="${v.id}">Preview (Simulated)</button>
            <button type="button" class="btn ${isSelected ? 'btn-primary' : 'btn-ghost'} btn-sm" data-select-voice="${v.id}">
              ${isSelected ? 'Active Voice' : 'Use Voice'}
            </button>
            ${!isDownloaded ? `<button type="button" class="btn btn-ghost btn-sm" data-download-voice="${v.id}">Simulate Download (${v.size})</button>` : ''}
          </div>
        </div>
      `;
    }).join('');

    list.querySelectorAll('[data-preview-voice]').forEach((btn) => {
      btn.addEventListener('click', () => {
        const v = DATA.voices.find((item) => item.id === btn.dataset.previewVoice);
        if (v) UI.showToast(`Simulated voice preview: ${v.name} (${v.style})`);
      });
    });

    list.querySelectorAll('[data-select-voice]').forEach((btn) => {
      btn.addEventListener('click', () => {
        state.selectedVoiceId = btn.dataset.selectVoice;
        saveState();
        renderVoices();
        renderProfile();
        UI.showToast('Narrator voice updated');
      });
    });

    list.querySelectorAll('[data-download-voice]').forEach((btn) => {
      btn.addEventListener('click', () => {
        const id = btn.dataset.downloadVoice;
        btn.textContent = 'Preparing pack…';
        setTimeout(() => {
          if (!state.downloadedVoiceIds.includes(id)) state.downloadedVoiceIds.push(id);
          saveState();
          renderVoices();
          renderSaved();
          UI.showToast('Simulated offline voice pack ready');
        }, 550);
      });
    });
  }

  /* ------------------------------------------------------------------------
     Saved Screen
     ------------------------------------------------------------------------ */
  function renderSaved() {
    const container = document.getElementById('saved-content-list');
    if (!container) return;

    document.querySelectorAll('[data-saved-tab]').forEach((t) => {
      t.classList.toggle('is-active', t.dataset.savedTab === state.savedTab);
    });

    const allSessions = [...DATA.sessions, ...state.customSessions];

    if (state.savedTab === 'meditations') {
      const items = allSessions.filter((s) => state.savedIds.includes(s.id));
      container.innerHTML = items.length
        ? items.map((s) => renderSessionCardHtml(s)).join('')
        : '<div class="surface-card muted" style="text-align:center;">No saved meditations yet.</div>';
      bindSessionCards(container);
    } else if (state.savedTab === 'affirmations') {
      const allAff = [...state.personalAffirmations, ...DATA.affirmations];
      const items = allAff.filter((a) => state.favAffirmationIds.includes(a.id));
      container.innerHTML = items.length
        ? items.map((a) => `<div class="surface-card"><p class="font-display" style="font-size:1.12rem;">"${state.language === 'hi' && a.hi ? a.hi : a.en}"</p></div>`).join('')
        : '<div class="surface-card muted" style="text-align:center;">No favourite affirmations yet.</div>';
    } else if (state.savedTab === 'custom') {
      container.innerHTML = state.customSessions.length
        ? state.customSessions.map((s) => renderSessionCardHtml(s)).join('')
        : '<div class="surface-card muted" style="text-align:center;">Create a custom session in Script Studio to see it here.</div>';
      bindSessionCards(container);
    } else if (state.savedTab === 'scripts') {
      container.innerHTML = state.importedScripts.length
        ? state.importedScripts.map((sc) => `
          <div class="surface-card">
            <div style="font-weight:600;font-size:0.9rem;">${sc.title}</div>
            <div style="font-size:0.76rem;color:var(--text-secondary);margin-top:4px;">${sc.lines} segments</div>
          </div>
        `).join('')
        : '<div class="surface-card muted" style="text-align:center;">No imported scripts yet. Use Script Studio to import.</div>';
    } else if (state.savedTab === 'downloads') {
      const packs = DATA.voices.filter((v) => state.downloadedVoiceIds.includes(v.id));
      container.innerHTML = packs.map((v) => `
        <div class="surface-card" style="display:flex;justify-content:space-between;align-items:center;">
          <div>
            <div style="font-weight:600;font-size:0.9rem;">${v.name}</div>
            <div style="font-size:0.75rem;color:var(--text-secondary);">${v.language} · ${v.size}</div>
          </div>
          <span class="badge badge-teal">Offline Ready</span>
        </div>
      `).join('');
    }
  }

  /* ------------------------------------------------------------------------
     Profile & Settings
     ------------------------------------------------------------------------ */
  function renderProfile() {
    const activeVoice = DATA.voices.find((v) => v.id === state.selectedVoiceId) || DATA.voices[0];
    const voiceLabel = document.getElementById('profile-active-voice');
    if (voiceLabel) voiceLabel.textContent = `${activeVoice.name} (${activeVoice.language})`;

    const langLabel = document.getElementById('profile-active-lang');
    if (langLabel) langLabel.textContent = state.language === 'hi' ? 'हिन्दी (Hindi)' : 'English';

    const remToggle = document.getElementById('setting-reminders-toggle');
    if (remToggle) remToggle.setAttribute('aria-checked', String(state.remindersEnabled));

    const statsEl = document.getElementById('profile-stats-row');
    if (statsEl) {
      statsEl.innerHTML = `
        <div class="surface-card" style="text-align:center;padding:12px;">
          <div class="font-display" style="font-size:1.5rem;color:var(--accent-primary);">${state.stats.minutes}</div>
          <div style="font-size:0.72rem;color:var(--text-secondary);">Minutes</div>
        </div>
        <div class="surface-card" style="text-align:center;padding:12px;">
          <div class="font-display" style="font-size:1.5rem;color:var(--accent-secondary);">${state.stats.sessions}</div>
          <div style="font-size:0.72rem;color:var(--text-secondary);">Sessions</div>
        </div>
        <div class="surface-card" style="text-align:center;padding:12px;">
          <div class="font-display" style="font-size:1.5rem;color:var(--accent-lavender);">${state.stats.streakDays}</div>
          <div style="font-size:0.72rem;color:var(--text-secondary);">Quiet Days</div>
        </div>
      `;
    }
  }

  function renderAll() {
    applyTheme(state.theme);
    applyLanguage(state.language);
    renderMoods();
    renderHome();
    renderExplore();
    renderScriptTimeline();
    renderVisualizations();
    renderAffirmations();
    renderVoices();
    renderSaved();
    renderProfile();
  }

  /* ------------------------------------------------------------------------
     Event Wiring
     ------------------------------------------------------------------------ */
  document.querySelectorAll('.bottom-nav .nav-item').forEach((btn) => {
    btn.addEventListener('click', () => {
      const target = btn.dataset.nav;
      NAV.navigateTo(target, {
        simulateLoad: target === 'explore' ? 'explore-load-container' : null
      });
    });
  });

  document.querySelectorAll('[data-go-screen]').forEach((btn) => {
    btn.addEventListener('click', () => {
      NAV.navigateTo(btn.dataset.goScreen, { parentTab: btn.dataset.parentTab });
    });
  });

  document.querySelectorAll('[data-nav-back]').forEach((btn) => {
    btn.addEventListener('click', () => NAV.goBack());
  });

  document.getElementById('explore-search-input')?.addEventListener('input', (e) => {
    state.searchQuery = e.target.value;
    renderExplore();
  });

  // Hero recommended session
  document.getElementById('home-hero-play')?.addEventListener('click', () => {
    player.openSession(DATA.sessions[0]);
  });

  // Quick Breathing Modal
  const breathDialog = document.getElementById('breathing-dialog');
  document.getElementById('open-quick-breath')?.addEventListener('click', () => {
    breathDialog?.showModal();
  });

  // Script Studio controls
  const scriptTextarea = document.getElementById('studio-script-input');
  if (scriptTextarea) {
    scriptTextarea.value = DATA.sampleScript;
  }

  document.getElementById('studio-generate-timeline')?.addEventListener('click', () => {
    const timelineWrap = document.getElementById('studio-timeline-container');
    NAV.showBriefSkeleton('studio-timeline-container');
    scriptSegments = UI.parseScriptToSegments(scriptTextarea.value);
    setTimeout(() => {
      renderScriptTimeline();
      UI.showToast(`Timeline built (${scriptSegments.length} segments)`);
    }, 350);
  });

  document.getElementById('studio-preview-btn')?.addEventListener('click', () => {
    UI.showToast('Simulated narration preview started');
    player.openSession({
      id: 'studio-preview',
      title: document.getElementById('studio-title-input')?.value || 'Custom Script Preview',
      category: 'Custom',
      durationMin: 5,
      bg: 'assets/backgrounds/moonlit-forest.svg',
      ambience: 'Soft Rain & Gentle Voice',
      description: 'Simulated Script Studio playback preview.',
      narrationLines: scriptSegments.filter((s) => s.type === 'narration').map((s) => s.text)
    });
  });

  document.getElementById('studio-save-btn')?.addEventListener('click', () => {
    const title = document.getElementById('studio-title-input')?.value.trim() || 'Untitled Midnight Script';
    const newSession = {
      id: `custom-${Date.now()}`,
      title,
      category: 'Custom',
      durationMin: Math.max(3, Math.ceil(scriptSegments.length * 0.8)),
      progressPct: 0,
      bg: 'assets/backgrounds/midnight-dreamscape.svg',
      ambience: 'Custom Script Studio',
      description: `${scriptSegments.length} timeline segments`,
      narrationLines: scriptSegments.filter((s) => s.type === 'narration').map((s) => s.text)
    };
    state.customSessions.unshift(newSession);
    state.savedIds.unshift(newSession.id);
    saveState();
    renderAll();
    UI.showToast('Saved custom session to Saved');
  });

  document.getElementById('studio-import-btn')?.addEventListener('click', () => {
    const imported = `[SOUND: ocean]\n[SPEED: slow]\nClose your eyes and picture calm moonlight on water.\n[BREATHE: 5s]\n[PAUSE: 12s]\nNotice how quiet the mind becomes when nothing is demanded.`;
    scriptTextarea.value = imported;
    scriptSegments = UI.parseScriptToSegments(imported);
    state.importedScripts.unshift({ title: 'Moonlight Ocean Import', lines: scriptSegments.length });
    saveState();
    renderScriptTimeline();
    renderSaved();
    UI.showToast('Sample script imported into Studio');
  });

  document.querySelectorAll('[data-insert-tag]').forEach((btn) => {
    btn.addEventListener('click', () => {
      const tag = btn.dataset.insertTag;
      if (!scriptTextarea) return;
      scriptTextarea.value = `${scriptTextarea.value.trim()}\n${tag}`;
      scriptSegments = UI.parseScriptToSegments(scriptTextarea.value);
      renderScriptTimeline();
    });
  });

  // Segment Editor Dialog save
  document.getElementById('seg-editor-form')?.addEventListener('submit', (e) => {
    e.preventDefault();
    const seg = scriptSegments.find((s) => s.id === selectedSegmentId);
    if (seg) {
      if (seg.type === 'narration') {
        seg.text = document.getElementById('seg-edit-text').value.trim() || seg.text;
      }
      seg.value = document.getElementById('seg-edit-value').value.trim() || seg.value;
      scriptTextarea.value = UI.serializeSegmentsToScript(scriptSegments);
      renderScriptTimeline();
      UI.showToast('Segment updated');
    }
    document.getElementById('segment-editor-dialog')?.close();
  });

  // Affirmations & Gratitude forms
  document.getElementById('add-affirmation-btn')?.addEventListener('click', () => {
    const input = document.getElementById('new-affirmation-input');
    const val = input?.value.trim();
    if (!val) return;
    const item = { id: `p-aff-${Date.now()}`, collection: 'Personal', en: val };
    state.personalAffirmations.unshift(item);
    state.favAffirmationIds.unshift(item.id);
    input.value = '';
    saveState();
    renderAffirmations();
    renderSaved();
    UI.showToast('Personal affirmation added');
  });

  document.getElementById('add-gratitude-btn')?.addEventListener('click', () => {
    const input = document.getElementById('new-gratitude-input');
    const val = input?.value.trim();
    if (!val) return;
    state.gratitudeNotes.unshift({ id: `g-${Date.now()}`, text: val, date: 'Just now' });
    input.value = '';
    saveState();
    renderAffirmations();
    UI.showToast('Gratitude note saved');
  });

  // Saved tabs
  document.querySelectorAll('[data-saved-tab]').forEach((btn) => {
    btn.addEventListener('click', () => {
      state.savedTab = btn.dataset.savedTab;
      renderSaved();
    });
  });

  // Voice filter
  document.querySelectorAll('[data-voice-filter]').forEach((btn) => {
    btn.addEventListener('click', () => {
      state.voiceFilter = btn.dataset.voiceFilter;
      document.querySelectorAll('[data-voice-filter]').forEach((b) => {
        b.classList.toggle('is-active', b.dataset.voiceFilter === state.voiceFilter);
      });
      renderVoices();
    });
  });

  // Profile Settings interactions
  document.getElementById('setting-lang-btn')?.addEventListener('click', () => {
    state.language = state.language === 'en' ? 'hi' : 'en';
    saveState();
    renderAll();
    UI.showToast(state.language === 'hi' ? 'भाषा हिन्दी में बदली गई' : 'Language set to English');
  });

  document.getElementById('setting-theme-btn')?.addEventListener('click', () => {
    state.theme = state.theme === 'midnight' ? 'dawn' : 'midnight';
    saveState();
    applyTheme(state.theme);
    UI.showToast(state.theme === 'dawn' ? 'Soft Dusk palette active' : 'Midnight Dreamscape active');
  });

  document.getElementById('setting-reminders-toggle')?.addEventListener('click', () => {
    state.remindersEnabled = !state.remindersEnabled;
    saveState();
    renderProfile();
    UI.showToast(state.remindersEnabled ? 'Gentle evening reminder enabled' : 'Reminders paused');
  });

  document.getElementById('setting-privacy-btn')?.addEventListener('click', () => {
    document.getElementById('privacy-dialog')?.showModal();
  });

  // Desktop Inspector Toolbar shortcuts
  document.getElementById('desktop-toggle-wide')?.addEventListener('click', () => {
    document.body.classList.toggle('is-wide-preview');
  });
  document.querySelectorAll('[data-jump-screen]').forEach((btn) => {
    btn.addEventListener('click', () => {
      NAV.navigateTo(btn.dataset.jumpScreen);
    });
  });
  document.getElementById('desktop-replay-intro')?.addEventListener('click', () => {
    UI.runIntro(() => {});
  });

  const onboarding = UI.initOnboarding(state, saveState, applyLanguage);
  document.getElementById('desktop-replay-onboarding')?.addEventListener('click', () => {
    onboarding.open();
  });

  UI.setupDialogFallbacks();
  renderAll();

  // Support optional ?view= deep-link for direct screen inspection
  const viewParam = new URLSearchParams(window.location.search).get('view');
  if (viewParam) {
    const introEl = document.getElementById('intro-overlay');
    if (introEl && viewParam !== 'intro') {
      introEl.classList.add('is-hidden');
      introEl.style.display = 'none';
    }
    if (viewParam === 'intro') {
      UI.runIntro(() => {});
    } else if (viewParam === 'onboarding') {
      onboarding.open();
    } else if (viewParam === 'player') {
      player.openSession(DATA.sessions[0]);
    } else {
      NAV.navigateTo(viewParam);
    }
  } else {
    // Start Live Intro -> Onboarding (if first launch) or Home
    UI.runIntro(() => {
      if (!state.onboarded) {
        onboarding.open();
      }
    });
  }
});
