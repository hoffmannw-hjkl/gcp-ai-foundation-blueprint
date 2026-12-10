let currentMode = 'rag'; // 'rag' ou 'split'
let activeUploadTab = 'file';
let selectedFile = null;

function setMode(mode) {
  currentMode = mode;
  const btnRag = document.getElementById('btn-mode-rag');
  const btnSplit = document.getElementById('btn-mode-split');

  if (mode === 'rag') {
    btnRag.className = 'px-3.5 py-1.5 rounded-lg text-xs font-medium transition-all duration-200 bg-blue-600 text-white shadow-sm flex items-center space-x-2';
    btnSplit.className = 'px-3.5 py-1.5 rounded-lg text-xs font-medium transition-all duration-200 text-slate-400 hover:text-white flex items-center space-x-2';
  } else {
    btnSplit.className = 'px-3.5 py-1.5 rounded-lg text-xs font-medium transition-all duration-200 bg-blue-600 text-white shadow-sm flex items-center space-x-2';
    btnRag.className = 'px-3.5 py-1.5 rounded-lg text-xs font-medium transition-all duration-200 text-slate-400 hover:text-white flex items-center space-x-2';
  }
}

function createIcon(className) {
  const icon = document.createElement('i');
  icon.className = className;
  return icon;
}

function setUploadButtonIdle(btn) {
  btn.replaceChildren(
    createIcon('fa-solid fa-cloud-arrow-up text-xs'),
    document.createTextNode(' '),
    Object.assign(document.createElement('span'), { textContent: 'Indexer dans le Corpus' })
  );
}

function setUploadButtonBusy(btn) {
  btn.replaceChildren(
    createIcon('fa-solid fa-circle-notch fa-spin'),
    document.createTextNode(' '),
    Object.assign(document.createElement('span'), { textContent: 'Indexation...' })
  );
}

function formatRetrievalEngineLabel(engine) {
  switch (engine) {
    case 'bigquery_vector_search':
      return 'BigQuery VECTOR_SEARCH';
    case 'vertex_embeddings_hybrid':
      return 'Vertex AI Embeddings + Hybride RRF';
    default:
      return 'Fallback Lexical (hors-ligne)';
  }
}

function updateHeaderRuntimePill(meta) {
  const pill = document.getElementById('runtime-status-pill');
  const dot = document.getElementById('runtime-status-dot');
  const text = document.getElementById('runtime-status-text');
  const armorText = document.getElementById('model-armor-header-text');
  const gcsBadge = document.getElementById('gcs-persist-badge');
  if (!pill || !dot || !text) return;

  if (meta.generation_mode === 'vertex_ai_live') {
    pill.className = 'flex items-center space-x-1.5 text-emerald-300 bg-emerald-500/10 px-2.5 py-1 rounded-full border border-emerald-500/30';
    dot.className = 'w-2 h-2 rounded-full bg-emerald-400 animate-pulse';
    text.textContent = `Vertex AI Live (${meta.model || 'gemini-3.8-flash'})`;
  } else if (meta.generation_mode === 'model_armor_blocked') {
    pill.className = 'flex items-center space-x-1.5 text-rose-300 bg-rose-500/10 px-2.5 py-1 rounded-full border border-rose-500/30';
    dot.className = 'w-2 h-2 rounded-full bg-rose-400';
    text.textContent = 'Bloqué par Model Armor';
  } else if (meta.generation_mode === 'local_fallback') {
    pill.className = 'flex items-center space-x-1.5 text-amber-300 bg-amber-500/10 px-2.5 py-1 rounded-full border border-amber-500/30';
    dot.className = 'w-2 h-2 rounded-full bg-amber-400';
    text.textContent = 'Mode Fallback Local (Hors-ligne)';
  } else {
    pill.className = 'flex items-center space-x-1.5 text-cyan-300 bg-cyan-500/10 px-2.5 py-1 rounded-full border border-cyan-500/30';
    dot.className = 'w-2 h-2 rounded-full bg-cyan-400';
    text.textContent = `Prêt (${meta.model || 'gemini-3.8-flash'})`;
  }

  if (armorText) {
    armorText.textContent = meta.model_armor_active
      ? 'WAF + Model Armor Actifs'
      : 'Cloud Armor WAF Actif';
  }
  if (gcsBadge && typeof meta.gcs_persisted === 'boolean') {
    gcsBadge.textContent = meta.gcs_persisted ? 'GCS Sync' : 'Local';
    gcsBadge.className = meta.gcs_persisted
      ? 'flex-shrink-0 text-[10px] px-1.5 py-0.5 rounded bg-emerald-500/10 text-emerald-400 border border-emerald-500/20'
      : 'flex-shrink-0 text-[10px] px-1.5 py-0.5 rounded bg-slate-800 text-slate-400';
  }
}

function renderRuntimeTelemetryBanner(container, meta) {
  container.classList.remove('hidden');
  const isLive = meta.generation_mode === 'vertex_ai_live';
  const isBlocked = meta.generation_mode === 'model_armor_blocked';

  if (isLive) {
    container.className = 'flex flex-wrap items-center gap-2 px-3 py-2 rounded-xl border text-[11px] bg-emerald-500/10 border-emerald-500/30 text-emerald-200';
  } else if (isBlocked) {
    container.className = 'flex flex-wrap items-center gap-2 px-3 py-2 rounded-xl border text-[11px] bg-rose-500/10 border-rose-500/30 text-rose-200';
  } else {
    container.className = 'flex flex-wrap items-center gap-2 px-3 py-2 rounded-xl border text-[11px] bg-amber-500/10 border-amber-500/30 text-amber-200';
  }

  const modeBadge = document.createElement('span');
  modeBadge.className = 'font-semibold flex items-center space-x-1.5';
  if (isLive) {
    modeBadge.append(
      createIcon('fa-solid fa-bolt text-emerald-400'),
      Object.assign(document.createElement('span'), { textContent: `Vertex AI Live · ${meta.model || 'gemini-3.8-flash'}` })
    );
  } else if (isBlocked) {
    modeBadge.append(
      createIcon('fa-solid fa-shield-virus text-rose-400'),
      Object.assign(document.createElement('span'), { textContent: 'Model Armor : Contenu Bloqué' })
    );
  } else {
    modeBadge.append(
      createIcon('fa-solid fa-triangle-exclamation text-amber-400'),
      Object.assign(document.createElement('span'), { textContent: 'FALLBACK LOCAL (Aucun appel Vertex AI live)' })
    );
  }

  const engineChip = document.createElement('span');
  engineChip.className = 'px-2 py-0.5 rounded-full bg-slate-950/70 border border-slate-700/80 text-slate-200';
  engineChip.textContent = `Retrieval : ${formatRetrievalEngineLabel(meta.retrieval_engine)}`;

  const nodes = [modeBadge, engineChip];

  if (meta.embedding_model) {
    const embChip = document.createElement('span');
    embChip.className = 'px-2 py-0.5 rounded-full bg-slate-950/70 border border-slate-700/80 text-slate-300';
    embChip.textContent = `Embeddings : ${meta.embedding_model}`;
    nodes.push(embChip);
  }

  if (meta.gcs_persisted) {
    const gcsChip = document.createElement('span');
    gcsChip.className = 'px-2 py-0.5 rounded-full bg-emerald-950/70 border border-emerald-700/60 text-emerald-300';
    gcsChip.textContent = 'GCS Persisté';
    nodes.push(gcsChip);
  }

  if (meta.bigquery_enabled) {
    const bqChip = document.createElement('span');
    bqChip.className = 'px-2 py-0.5 rounded-full bg-blue-950/70 border border-blue-700/60 text-blue-300';
    bqChip.textContent = 'BigQuery Vector Actif';
    nodes.push(bqChip);
  }

  if (meta.model_armor_active) {
    const armorNote = document.createElement('span');
    armorNote.className = 'px-2 py-0.5 rounded-full bg-indigo-950/80 border border-indigo-500/40 text-indigo-200';
    armorNote.textContent = 'Model Armor actif (réponse tamponnée pour validation sécurité)';
    nodes.push(armorNote);
  }

  container.replaceChildren(...nodes);
  updateHeaderRuntimePill(meta);
}

async function loadHealthStatus() {
  try {
    const res = await fetch('/healthz');
    if (!res.ok) return;
    const h = await res.json();
    const bucketEl = document.getElementById('rag-bucket-display');
    if (bucketEl && h.rag_bucket) {
      bucketEl.textContent = `gs://${h.rag_bucket}`;
    }
    updateHeaderRuntimePill({
      generation_mode: 'ready',
      model: h.model,
      model_armor_active: h.model_armor_active,
      gcs_persisted: h.gcs_persisted
    });
  } catch (_) {
    // Ignore transient healthz errors during local startup
  }
}

async function loadDocuments() {
  const res = await fetch('/api/documents');
  if (!res.ok) return;
  const docs = await res.json();
  const listEl = document.getElementById('doc-list');
  document.getElementById('doc-count').textContent = `${docs.length} docs`;

  const fragment = document.createDocumentFragment();
  for (const d of docs) {
    const card = document.createElement('div');
    card.className = 'p-3 bg-slate-950/80 border border-slate-800 rounded-xl hover:border-slate-700 transition-all text-xs';

    const header = document.createElement('div');
    header.className = 'flex items-start justify-between gap-2 mb-1';

    const titleEl = document.createElement('h4');
    titleEl.className = 'font-semibold text-slate-200 truncate';
    titleEl.title = String(d.title || '');
    titleEl.textContent = String(d.title || '');

    const badge = document.createElement('span');
    const isReady = d.status === 'ready';
    badge.className = 'flex-shrink-0 text-[10px] px-2 py-0.5 rounded-full ' + (
      isReady
        ? 'bg-emerald-500/10 text-emerald-400 border border-emerald-500/20'
        : 'bg-amber-500/10 text-amber-400 border border-amber-500/20 animate-pulse'
    );
    badge.textContent = isReady ? 'Indexé' : 'Indexation...';

    header.append(titleEl, badge);

    const sourceEl = document.createElement('p');
    sourceEl.className = 'text-[11px] text-slate-500 truncate mb-1.5';
    sourceEl.textContent = String(d.source || '');

    const snippetEl = document.createElement('p');
    snippetEl.className = 'text-[11px] text-slate-400 line-clamp-2';
    snippetEl.textContent = String(d.snippet || '');

    card.append(header, sourceEl, snippetEl);
    fragment.appendChild(card);
  }
  listEl.replaceChildren(fragment);
}

function openUploadModal() {
  const modal = document.getElementById('upload-modal');
  modal.classList.remove('hidden');
  modal.classList.add('flex');
}

function closeUploadModal() {
  const modal = document.getElementById('upload-modal');
  modal.classList.add('hidden');
  modal.classList.remove('flex');
}

function switchUploadTab(tab) {
  activeUploadTab = tab;
  const tabFile = document.getElementById('tab-file');
  const tabText = document.getElementById('tab-text');
  const formFile = document.getElementById('form-file-mode');
  const formText = document.getElementById('form-text-mode');

  if (tab === 'file') {
    tabFile.className = 'pb-2 px-3 border-b-2 border-blue-500 text-blue-400';
    tabText.className = 'pb-2 px-3 border-b-2 border-transparent text-slate-400 hover:text-slate-200';
    formFile.classList.remove('hidden');
    formText.classList.add('hidden');
  } else {
    tabText.className = 'pb-2 px-3 border-b-2 border-blue-500 text-blue-400';
    tabFile.className = 'pb-2 px-3 border-b-2 border-transparent text-slate-400 hover:text-slate-200';
    formText.classList.remove('hidden');
    formFile.classList.add('hidden');
  }
}

function handleFileSelect(e) {
  const file = e.target.files[0];
  if (!file) return;

  selectedFile = file;
  document.getElementById('file-picker-label').textContent = 'Fichier sélectionné : ' + file.name;
  document.getElementById('file-name-display').textContent = file.name;

  const sizeStr = file.size < 1024 * 1024
    ? (file.size / 1024).toFixed(1) + ' Ko'
    : (file.size / (1024 * 1024)).toFixed(2) + ' Mo';
  document.getElementById('file-size-display').textContent = sizeStr;
  document.getElementById('file-preview-info').classList.remove('hidden');
}

async function submitUpload() {
  const btn = document.getElementById('btn-submit-upload');
  btn.disabled = true;
  setUploadButtonBusy(btn);

  try {
    if (activeUploadTab === 'file') {
      if (!selectedFile) {
        alert('Veuillez sélectionner un fichier');
        return;
      }

      const formData = new FormData();
      formData.append('file', selectedFile);
      formData.append('title', selectedFile.name);

      const res = await fetch('/api/documents/upload', {
        method: 'POST',
        body: formData
      });

      if (!res.ok) throw new Error("Erreur lors de l'upload du fichier");
    } else {
      const title = document.getElementById('modal-title').value;
      const source = document.getElementById('modal-source').value;
      const content = document.getElementById('modal-content').value;

      if (!title || !content) {
        alert('Titre et contenu requis');
        return;
      }

      const res = await fetch('/api/documents/upload', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ title, source: source || 'gs://user-upload/doc.txt', content })
      });

      if (!res.ok) throw new Error("Erreur lors de l'envoi du document");
    }

    closeUploadModal();
    selectedFile = null;
    document.getElementById('file-picker').value = '';
    document.getElementById('file-preview-info').classList.add('hidden');
    document.getElementById('file-picker-label').textContent = 'Cliquez pour choisir un fichier';
    loadDocuments();
  } catch (err) {
    alert(err.message);
  } finally {
    btn.disabled = false;
    setUploadButtonIdle(btn);
  }
}

function suggestQuestion(q) {
  const input = document.getElementById('user-input');
  input.value = q;
  input.focus();
}

async function handleUserSubmit(e) {
  e.preventDefault();
  const input = document.getElementById('user-input');
  const query = input.value.trim();
  if (!query) return;

  input.value = '';
  appendUserMessage(query);

  if (currentMode === 'split') {
    renderSplitResponse(query);
  } else {
    renderRAGResponse(query);
  }
}

function appendUserMessage(text) {
  const c = document.getElementById('messages-container');
  const div = document.createElement('div');
  div.className = 'flex justify-end';

  const bubble = document.createElement('div');
  bubble.className = 'bg-blue-600 text-white rounded-2xl rounded-tr-none px-4 py-3 text-sm max-w-xl shadow-md';
  bubble.textContent = text;

  div.appendChild(bubble);
  c.appendChild(div);
  c.scrollTop = c.scrollHeight;
}

async function renderRAGResponse(query) {
  const c = document.getElementById('messages-container');
  const resDiv = document.createElement('div');
  resDiv.className = 'flex items-start space-x-3 max-w-3xl';

  const avatar = document.createElement('div');
  avatar.className = 'w-8 h-8 rounded-lg bg-indigo-600 flex items-center justify-center flex-shrink-0 text-white text-sm';
  avatar.appendChild(createIcon('fa-solid fa-wand-magic-sparkles text-cyan-300'));

  const panel = document.createElement('div');
  panel.className = 'flex-1 bg-slate-900 border border-slate-800 rounded-2xl rounded-tl-none p-4 text-sm text-slate-200 shadow-sm space-y-3';

  const statusEl = document.createElement('div');
  statusEl.className = 'text-xs text-cyan-400 flex items-center space-x-2 animate-pulse';
  statusEl.append(
    createIcon('fa-solid fa-circle-notch fa-spin'),
    Object.assign(document.createElement('span'), { textContent: 'Consultation du corpus documentaire...' })
  );

  const metaEl = document.createElement('div');
  metaEl.className = 'hidden';

  const retrievalEl = document.createElement('div');
  retrievalEl.className = 'hidden flex-wrap gap-2 text-xs';

  const textEl = document.createElement('div');
  textEl.className = 'leading-relaxed whitespace-pre-wrap font-normal';

  const sourcesEl = document.createElement('div');
  sourcesEl.className = 'hidden pt-3 border-t border-slate-800/80 text-xs';

  panel.append(metaEl, statusEl, retrievalEl, textEl, sourcesEl);
  resDiv.append(avatar, panel);
  c.appendChild(resDiv);
  c.scrollTop = c.scrollHeight;

  const eventSource = new EventSource(`/api/chat/stream?q=${encodeURIComponent(query)}`);

  eventSource.addEventListener('meta', (e) => {
    const meta = JSON.parse(e.data);
    renderRuntimeTelemetryBanner(metaEl, meta);
    c.scrollTop = c.scrollHeight;
  });

  eventSource.addEventListener('status', (e) => {
    const d = JSON.parse(e.data);
    statusEl.replaceChildren(
      createIcon('fa-solid fa-check text-emerald-400'),
      Object.assign(document.createElement('span'), { textContent: String(d.message || '') })
    );
  });

  eventSource.addEventListener('retrieval', (e) => {
    const chunks = JSON.parse(e.data);
    retrievalEl.classList.remove('hidden');

    const header = document.createElement('div');
    header.className = 'w-full text-[11px] font-semibold uppercase tracking-wider text-slate-400 mb-1';
    header.append(
      createIcon('fa-solid fa-search text-blue-400 mr-1'),
      document.createTextNode(' Passages extraits pour le grounding :')
    );

    const nodes = [header];
    for (const ch of chunks) {
      const chip = document.createElement('span');
      chip.className = 'inline-flex items-center px-2 py-1 rounded bg-slate-950 border border-slate-800 text-[11px] text-slate-300';
      chip.append(
        createIcon('fa-solid fa-file-lines text-cyan-400 mr-1.5'),
        document.createTextNode(String(ch.document_title || ''))
      );
      nodes.push(chip);
    }
    retrievalEl.replaceChildren(...nodes);
    c.scrollTop = c.scrollHeight;
  });

  eventSource.addEventListener('token', (e) => {
    textEl.textContent += String(JSON.parse(e.data));
    c.scrollTop = c.scrollHeight;
  });

  eventSource.addEventListener('done', () => {
    statusEl.remove();
    eventSource.close();
  });

  eventSource.addEventListener('error', () => {
    eventSource.close();
  });
}

async function renderSplitResponse(query) {
  const c = document.getElementById('messages-container');
  const splitDiv = document.createElement('div');
  splitDiv.className = 'w-full bg-slate-900/60 border border-slate-800 rounded-2xl p-5 space-y-4';

  const topBar = document.createElement('div');
  topBar.className = 'flex items-center justify-between pb-3 border-b border-slate-800 text-xs';

  const queryTitle = document.createElement('span');
  queryTitle.className = 'font-bold text-slate-200';
  queryTitle.textContent = `🔍 Comparatif Avant / Après : "${query}"`;

  const subtitle = document.createElement('span');
  subtitle.className = 'text-slate-400';
  subtitle.textContent = 'Effet Démonstratif Immédiat';
  topBar.append(queryTitle, subtitle);

  const grid = document.createElement('div');
  grid.className = 'grid grid-cols-1 md:grid-cols-2 gap-4';

  // Colonne Gauche : Recherche Mots-Clés Classique
  const leftCol = document.createElement('div');
  leftCol.className = 'bg-slate-950 border border-slate-800/80 rounded-xl p-4 space-y-3';

  const leftHeader = document.createElement('div');
  leftHeader.className = 'flex items-center space-x-2 text-xs font-bold text-amber-400';
  leftHeader.append(
    createIcon('fa-solid fa-magnifying-glass'),
    Object.assign(document.createElement('span'), { textContent: 'Recherche Classique (Extraits Bruts)' })
  );

  const leftHint = document.createElement('p');
  leftHint.className = 'text-[11px] text-slate-400 italic';
  leftHint.textContent = 'Résultats bruts sans compréhension sémantique ni synthèse :';

  const classicEl = document.createElement('div');
  classicEl.className = 'space-y-2 text-xs text-slate-300';
  classicEl.appendChild(createIcon('fa-solid fa-circle-notch fa-spin text-slate-500'));

  leftCol.append(leftHeader, leftHint, classicEl);

  // Colonne Droite : RAG Groundé GenAI
  const rightCol = document.createElement('div');
  rightCol.className = 'bg-slate-950 border border-blue-500/30 rounded-xl p-4 space-y-3 shadow-lg shadow-blue-500/5';

  const rightHeader = document.createElement('div');
  rightHeader.className = 'flex items-center space-x-2 text-xs font-bold text-cyan-400';
  rightHeader.append(
    createIcon('fa-solid fa-wand-magic-sparkles'),
    Object.assign(document.createElement('span'), { textContent: 'RAG Synthétisé (Gemini 3.8 Flash + Grounding)' })
  );

  const rightHint = document.createElement('p');
  rightHint.className = 'text-[11px] text-slate-400 italic';
  rightHint.textContent = 'Compréhension, synthèse et citations contextuelles :';

  const splitMetaEl = document.createElement('div');
  splitMetaEl.className = 'hidden';

  const ragEl = document.createElement('div');
  ragEl.className = 'text-xs text-slate-200 leading-relaxed whitespace-pre-wrap';

  rightCol.append(rightHeader, rightHint, splitMetaEl, ragEl);

  grid.append(leftCol, rightCol);
  splitDiv.append(topBar, grid);
  c.appendChild(splitDiv);
  c.scrollTop = c.scrollHeight;

  // 1. Appel Classic Search
  fetch(`/api/search/classic?q=${encodeURIComponent(query)}`)
    .then((r) => r.json())
    .then((data) => {
      if (!data.results || data.results.length === 0) {
        const empty = document.createElement('p');
        empty.className = 'text-slate-500';
        empty.textContent = 'Aucun mot-clé direct trouvé.';
        classicEl.replaceChildren(empty);
      } else {
        const nodes = data.results.map((r) => {
          const item = document.createElement('div');
          item.className = 'p-2.5 bg-slate-900 rounded-lg border border-slate-800';

          const itemTitle = document.createElement('div');
          itemTitle.className = 'font-semibold text-slate-200 mb-1';
          itemTitle.textContent = String(r.document_title || '');

          const itemSnippet = document.createElement('div');
          itemSnippet.className = 'text-[11px] text-slate-400';
          itemSnippet.textContent = String(r.snippet || '');

          item.append(itemTitle, itemSnippet);
          return item;
        });
        classicEl.replaceChildren(...nodes);
      }
    })
    .catch(() => {
      const errP = document.createElement('p');
      errP.className = 'text-rose-400';
      errP.textContent = 'Erreur lors de la recherche classique.';
      classicEl.replaceChildren(errP);
    });

  // 2. Stream RAG
  const eventSource = new EventSource(`/api/chat/stream?q=${encodeURIComponent(query)}`);

  eventSource.addEventListener('meta', (e) => {
    const meta = JSON.parse(e.data);
    renderRuntimeTelemetryBanner(splitMetaEl, meta);
    c.scrollTop = c.scrollHeight;
  });

  eventSource.addEventListener('token', (e) => {
    ragEl.textContent += String(JSON.parse(e.data));
    c.scrollTop = c.scrollHeight;
  });

  eventSource.addEventListener('done', () => eventSource.close());
  eventSource.addEventListener('error', () => eventSource.close());
}

document.addEventListener('DOMContentLoaded', () => {
  document.getElementById('btn-mode-rag').addEventListener('click', () => setMode('rag'));
  document.getElementById('btn-mode-split').addEventListener('click', () => setMode('split'));
  document.getElementById('upload-dropzone').addEventListener('click', openUploadModal);
  document.getElementById('chat-form').addEventListener('submit', handleUserSubmit);
  document.getElementById('btn-suggest-question').addEventListener('click', () => {
    suggestQuestion('Quelles sont les règles WAF et les seuils de budget FinOps ?');
  });
  document.getElementById('btn-close-modal-x').addEventListener('click', closeUploadModal);
  document.getElementById('btn-cancel-modal').addEventListener('click', closeUploadModal);
  document.getElementById('tab-file').addEventListener('click', () => switchUploadTab('file'));
  document.getElementById('tab-text').addEventListener('click', () => switchUploadTab('text'));
  document.getElementById('file-picker-trigger').addEventListener('click', () => {
    document.getElementById('file-picker').click();
  });
  document.getElementById('file-picker').addEventListener('change', handleFileSelect);
  document.getElementById('btn-submit-upload').addEventListener('click', submitUpload);

  loadHealthStatus();
  loadDocuments();
});
