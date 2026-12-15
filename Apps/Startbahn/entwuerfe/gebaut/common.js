// Statusleiste und Menüleiste wie RootView.swift. Aufruf: <body data-tab="flights"> … <script src="common.js"></script>
(function () {
  const S = { // SF-Symbole nachgezeichnet (Näherung)
    airplane: '<path d="M21.5 12c0-.8-.7-1.3-1.6-1.3h-5.2L9.9 3.2H8.2l2.3 7.5H6L4.3 8.4H3l1 3.6-1 3.6h1.3L6 13.3h4.5l-2.3 7.5h1.7l4.8-7.5h5.2c.9 0 1.6-.5 1.6-1.3z" fill="currentColor"/>',
    magnifyingglass: '<circle cx="10.2" cy="10.2" r="6.3" fill="none" stroke="currentColor" stroke-width="SW"/><path d="M14.8 14.8l5.4 5.4" stroke="currentColor" stroke-width="SW" stroke-linecap="round"/>',
    scalemass: '<path d="M7.2 8.2h9.6l3 11.6H4.2z" fill="none" stroke="currentColor" stroke-width="SW" stroke-linejoin="round"/><circle cx="12" cy="5.4" r="2.2" fill="none" stroke="currentColor" stroke-width="SW"/>',
    'book.closed': '<path d="M6 3.5h11.5a1 1 0 0 1 1 1v15a1 1 0 0 1-1 1H6.8A1.8 1.8 0 0 1 5 18.7V5.3a1.8 1.8 0 0 1 1-1.8z" fill="none" stroke="currentColor" stroke-width="SW" stroke-linejoin="round"/><path d="M8.6 3.6v16.8" stroke="currentColor" stroke-width="SW"/>',
    person: '<circle cx="12" cy="7.6" r="3.9" fill="none" stroke="currentColor" stroke-width="SW"/><path d="M4.5 20.5c.6-4 3.6-6.2 7.5-6.2s6.9 2.2 7.5 6.2z" fill="none" stroke="currentColor" stroke-width="SW" stroke-linejoin="round"/>'
  };
  window.sfSymbol = (name, sw) => `<svg viewBox="0 0 24 24">${S[name].replace(/SW/g, sw || 1.5)}</svg>`;
  const phone = document.querySelector('.phone');
  const status = document.createElement('div');
  status.className = 'status';
  status.innerHTML = `<span>9:41</span><svg width="72" height="13" viewBox="0 0 72 13"><g fill="#000">
    <rect x="0" y="8" width="3.2" height="4.5" rx=".8"/><rect x="4.8" y="5.8" width="3.2" height="6.7" rx=".8"/>
    <rect x="9.6" y="3.4" width="3.2" height="9.1" rx=".8"/><rect x="14.4" y="1" width="3.2" height="11.5" rx=".8"/></g>
    <path d="M23.5 4.2Q30-1.4 36.5 4.2M26 7Q30 3.6 34 7M28.6 9.8Q30 8.7 31.4 9.8" fill="none" stroke="#000" stroke-width="1.9" stroke-linecap="round"/>
    <rect x="43" y=".8" width="25" height="11.6" rx="3.6" fill="none" stroke="#000" opacity=".4"/>
    <rect x="45" y="2.8" width="21" height="7.6" rx="2" fill="#000"/><path d="M69.6 4.6v4" stroke="#000" stroke-width="1.6" opacity=".4" stroke-linecap="round"/></svg>`;
  phone.appendChild(status);
  const on = document.body.dataset.tab;
  const tabs = [['flights', 'Flüge', 'airplane'], ['add', 'Suche', 'magnifyingglass'], ['rights', 'Rechte', 'scalemass'],
                ['logbook', 'Logbuch', 'book.closed'], ['me', 'Ich', 'person']];
  const bar = document.createElement('nav');
  bar.className = 'tabbar';
  bar.innerHTML = tabs.map(([k, t, s]) => `<div class="tab${k === on ? ' on' : ''}">${sfSymbol(s, k === on ? 2 : 1.5)}<span>${t}</span></div>`).join('');
  phone.appendChild(bar);
  const home = document.createElement('div'); home.className = 'home'; phone.appendChild(home);
  // FlapText: <span class="flap" data-t="06:50" data-size="30"></span>
  document.querySelectorAll('.flap[data-t]').forEach(el => {
    const size = +el.dataset.size;
    el.innerHTML = [...el.dataset.t].map(ch => ch === ':'
      ? `<span class="c" style="gap:${size * .28}px;padding:0 ${size * .12}px"><i style="width:${size * .42}px"></i><i style="width:${size * .42}px"></i></span>`
      : `<span class="d" style="font-size:${size * 1.6}px">${ch}</span>`).join('');
  });
})();
