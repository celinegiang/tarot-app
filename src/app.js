(() => {
  const $ = (id) => document.getElementById(id);
  const screens = {
    topic: $('screen-topic'),
    count: $('screen-count'),
    reveal: $('screen-reveal'),
  };
  const TOPIC_TITLES = { love: 'Love', career: 'Career', self: 'Self', other: 'Open question' };
  const POSITIONS = {
    1: [''],
    2: ['You', 'The path'],
    3: ['Past', 'Present', 'Future'],
  };

  const state = { topic: null, count: null, selected: null };
  let timers = [];

  function show(name) {
    Object.entries(screens).forEach(([k, el]) => el.classList.toggle('active', k === name));
  }

  // Unbiased random draw without duplicates.
  function randInt(max) {
    const lim = Math.floor(0x100000000 / max) * max;
    const buf = new Uint32Array(1);
    do { crypto.getRandomValues(buf); } while (buf[0] >= lim);
    return buf[0] % max;
  }
  function draw(n) {
    const deck = CARDS.map((_, i) => i);
    for (let i = deck.length - 1; i > 0; i--) {
      const j = randInt(i + 1);
      [deck[i], deck[j]] = [deck[j], deck[i]];
    }
    return deck.slice(0, n);
  }

  // Screen 1: topic
  document.querySelectorAll('[data-topic]').forEach((btn) => {
    btn.addEventListener('click', () => {
      state.topic = btn.dataset.topic;
      state.count = null;
      $('topic-label').textContent = TOPIC_TITLES[state.topic];
      document.querySelectorAll('[data-count]').forEach((b) => b.classList.remove('selected'));
      $('pick-btn').disabled = true;
      show('count');
    });
  });

  // Screen 2: count + pick
  $('back-to-topic').addEventListener('click', () => show('topic'));
  document.querySelectorAll('[data-count]').forEach((btn) => {
    btn.addEventListener('click', () => {
      state.count = Number(btn.dataset.count);
      document.querySelectorAll('[data-count]').forEach((b) => b.classList.toggle('selected', b === btn));
      $('pick-btn').disabled = false;
    });
  });
  $('pick-btn').addEventListener('click', () => {
    if (!state.count) return;
    reveal(draw(state.count));
  });

  // Screen 3: reveal
  function reveal(indexes) {
    timers.forEach(clearTimeout);
    timers = [];
    state.selected = null;
    $('detail').hidden = true;
    $('hint').hidden = false;
    $('hint').textContent = 'Tap a card to read its meaning';

    const spread = $('spread');
    spread.innerHTML = '';
    const labels = POSITIONS[indexes.length];

    indexes.forEach((ci, i) => {
      const c = CARDS[ci];
      const slot = document.createElement('div');
      slot.className = 'slot';
      slot.innerHTML = `
        <button class="card" aria-label="${c.name}" disabled>
          <span class="inner">
            <span class="face back"><img src="${ART_BACK}" alt="" /></span>
            <span class="face front">
              <span class="num">${c.num}</span>
              <span class="art"><img src="${ART[ci]}" alt="" /></span>
              <span class="name">${c.name}</span>
            </span>
          </span>
        </button>
        <span class="pos">${labels[i]}</span>`;
      const card = slot.querySelector('.card');
      card.addEventListener('click', () => select(ci, card));
      spread.appendChild(slot);

      timers.push(setTimeout(() => {
        card.classList.add('flipped');
        card.disabled = false;
      }, 500 + i * 450));
    });
    show('reveal');
  }

  function select(ci, cardEl) {
    document.querySelectorAll('.card').forEach((el) => el.classList.toggle('selected', el === cardEl));
    const c = CARDS[ci];
    $('hint').hidden = true;
    $('detail-name').textContent = c.name;
    $('detail-keywords').textContent = c.kw;
    $('detail-desc').textContent = c.desc;
    $('detail-topic').textContent = c[state.topic];
    const d = $('detail');
    d.hidden = false;
    d.classList.remove('fade');
    void d.offsetWidth;
    d.classList.add('fade');
  }

  $('again-btn').addEventListener('click', () => {
    timers.forEach(clearTimeout);
    show('topic');
  });
})();
(() => {
  const $ = (id) => document.getElementById(id);
  const screens = {
    topic: $('screen-topic'),
    count: $('screen-count'),
    reveal: $('screen-reveal'),
  };
  const SVG = (inner) =>
    `<svg viewBox="0 0 100 100" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">${inner}</svg>`;
  const TOPIC_TITLES = { love: 'Love', career: 'Career', self: 'Self', other: 'Open question' };
  const POSITIONS = {
    1: [''],
    2: ['You', 'The path'],
    3: ['Past', 'Present', 'Future'],
  };

  const state = { topic: null, count: null, selected: null };
  let timers = [];

  function show(name) {
    Object.entries(screens).forEach(([k, el]) => el.classList.toggle('active', k === name));
  }

  // Unbiased random draw without duplicates.
  function randInt(max) {
    const lim = Math.floor(0x100000000 / max) * max;
    const buf = new Uint32Array(1);
    do { crypto.getRandomValues(buf); } while (buf[0] >= lim);
    return buf[0] % max;
  }
  function draw(n) {
    const deck = CARDS.map((_, i) => i);
    for (let i = deck.length - 1; i > 0; i--) {
      const j = randInt(i + 1);
      [deck[i], deck[j]] = [deck[j], deck[i]];
    }
    return deck.slice(0, n);
  }

  // Screen 1: topic
  document.querySelectorAll('[data-topic]').forEach((btn) => {
    btn.addEventListener('click', () => {
      state.topic = btn.dataset.topic;
      state.count = null;
      $('topic-label').textContent = TOPIC_TITLES[state.topic];
      document.querySelectorAll('[data-count]').forEach((b) => b.classList.remove('selected'));
      $('pick-btn').disabled = true;
      show('count');
    });
  });

  // Screen 2: count + pick
  $('back-to-topic').addEventListener('click', () => show('topic'));
  document.querySelectorAll('[data-count]').forEach((btn) => {
    btn.addEventListener('click', () => {
      state.count = Number(btn.dataset.count);
      document.querySelectorAll('[data-count]').forEach((b) => b.classList.toggle('selected', b === btn));
      $('pick-btn').disabled = false;
    });
  });
  $('pick-btn').addEventListener('click', () => {
    if (!state.count) return;
    reveal(draw(state.count));
  });

  // Screen 3: reveal
  function reveal(indexes) {
    timers.forEach(clearTimeout);
    timers = [];
    state.selected = null;
    $('detail').hidden = true;
    $('hint').hidden = false;
    $('hint').textContent = 'Tap a card to read its meaning';

    const spread = $('spread');
    spread.innerHTML = '';
    const labels = POSITIONS[indexes.length];

    indexes.forEach((ci, i) => {
      const c = CARDS[ci];
      const slot = document.createElement('div');
      slot.className = 'slot';
      slot.innerHTML = `
        <button class="card" aria-label="${c.name}" disabled>
          <span class="inner">
            <span class="face back">${SVG('<circle cx="50" cy="50" r="22"/><circle cx="50" cy="50" r="4"/><path d="M50 14v14M50 72v14M14 50h14M72 50h14"/>')}</span>
            <span class="face front">
              <span class="num">${c.num}</span>
              <span class="art">${SVG(c.art)}</span>
              <span class="name">${c.name}</span>
            </span>
          </span>
        </button>
        <span class="pos">${labels[i]}</span>`;
      const card = slot.querySelector('.card');
      card.addEventListener('click', () => select(ci, card));
      spread.appendChild(slot);

      timers.push(setTimeout(() => {
        card.classList.add('flipped');
        card.disabled = false;
      }, 500 + i * 450));
    });
    show('reveal');
  }

  function select(ci, cardEl) {
    document.querySelectorAll('.card').forEach((el) => el.classList.toggle('selected', el === cardEl));
    const c = CARDS[ci];
    $('hint').hidden = true;
    $('detail-name').textContent = c.name;
    $('detail-keywords').textContent = c.kw;
    $('detail-desc').textContent = c.desc;
    $('detail-topic').textContent = c[state.topic];
    const d = $('detail');
    d.hidden = false;
    d.classList.remove('fade');
    void d.offsetWidth;
    d.classList.add('fade');
  }

  $('again-btn').addEventListener('click', () => {
    timers.forEach(clearTimeout);
    show('topic');
  });
})();
