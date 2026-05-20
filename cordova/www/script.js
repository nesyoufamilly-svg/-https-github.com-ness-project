function initApp() {
  const button = document.getElementById('themeButton');
  const iconCard = document.querySelector('.icon-card');
  const gradients = [
    ['#4f46e5', '#0ea5e9'],
    ['#16a34a', '#10b981'],
    ['#ea580c', '#f97316'],
    ['#e11d48', '#ec4899'],
  ];
  let currentIndex = 0;

  if (!button || !iconCard) return;

  button.addEventListener('click', () => {
    currentIndex = (currentIndex + 1) % gradients.length;
    const [start, end] = gradients[currentIndex];
    const svg = iconCard.querySelector('svg');
    if (!svg) return;
    const stops = svg.querySelectorAll('stop');
    if (stops.length >= 2) {
      stops[0].setAttribute('stop-color', start);
      stops[1].setAttribute('stop-color', end);
    }
  });
}

// Initialize on Cordova deviceready or on DOMContentLoaded for web
if (window && window.cordova) {
  document.addEventListener('deviceready', initApp, false);
} else {
  document.addEventListener('DOMContentLoaded', initApp, false);
}

