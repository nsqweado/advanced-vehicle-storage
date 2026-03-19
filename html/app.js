const app = document.getElementById('app');
const garageTitle = document.getElementById('garageTitle');
const eyebrow = document.getElementById('eyebrow');
const vehicleList = document.getElementById('vehicleList');
const emptyState = document.getElementById('emptyState');
const emptyTitle = document.getElementById('emptyTitle');
const emptyDesc = document.getElementById('emptyDesc');
const closeBtn = document.getElementById('closeBtn');
const searchInput = document.getElementById('searchInput');
const spawnBtn = document.getElementById('spawnBtn');
const renameBtn = document.getElementById('renameBtn');

const previewImage = document.getElementById('previewImage');
const previewName = document.getElementById('previewName');
const previewCustomName = document.getElementById('previewCustomName');
const previewState = document.getElementById('previewState');
const previewPlate = document.getElementById('previewPlate');
const previewModel = document.getElementById('previewModel');
const previewFuel = document.getElementById('previewFuel');
const previewEngine = document.getElementById('previewEngine');
const previewBody = document.getElementById('previewBody');
const previewNote = document.getElementById('previewNote');

const renameModal = document.getElementById('renameModal');
const renameInput = document.getElementById('renameInput');
const renameTitle = document.getElementById('renameTitle');
const renameDesc = document.getElementById('renameDesc');
const renameSave = document.getElementById('renameSave');
const renameCancel = document.getElementById('renameCancel');

const labelPlate = document.getElementById('labelPlate');
const labelVehicleName = document.getElementById('labelVehicleName');
const labelFuel = document.getElementById('labelFuel');
const labelEngine = document.getElementById('labelEngine');
const labelBody = document.getElementById('labelBody');

const resourceName = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'nsq_garage';

let allVehicles = [];
let filteredVehicles = [];
let selectedIndex = 0;
let locale = {};

function post(event, data = {}) {
  return fetch(`https://${resourceName}/${event}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json; charset=UTF-8' },
    body: JSON.stringify(data),
  }).then((r) => r.json().catch(() => ({})));
}

function t(path, fallback = path) {
  const keys = path.split('.');
  let cur = locale;
  for (const key of keys) {
    if (!cur || typeof cur !== 'object') return fallback;
    cur = cur[key];
  }
  return cur ?? fallback;
}

function escapeHtml(value) {
  return String(value ?? '')
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#039;');
}

function getSelectedVehicle() {
  return filteredVehicles[selectedIndex] || filteredVehicles[0] || null;
}

function renderVehicleList() {
  vehicleList.innerHTML = '';

  if (!filteredVehicles.length) {
    vehicleList.classList.add('hidden');
    emptyState.classList.remove('hidden');
    return;
  }

  vehicleList.classList.remove('hidden');
  emptyState.classList.add('hidden');

  vehicleList.innerHTML = filteredVehicles.map((vehicle, index) => {
    const active = index === selectedIndex ? 'active' : '';
    const title = vehicle.customName && vehicle.customName.trim() !== '' ? vehicle.customName : vehicle.name;
    return `
      <button class="list-card ${active}" data-index="${index}">
        <div class="list-card-image-wrap">
          <img class="list-card-image" src="${escapeHtml(vehicle.image)}" alt="${escapeHtml(vehicle.name)}" onerror="this.onerror=null;this.src='img/placeholder.svg';" />
        </div>
        <div class="list-card-info">
          <div class="list-card-title">${escapeHtml(title)}</div>
          <div class="list-card-subtitle">${escapeHtml(vehicle.name)} • ${escapeHtml(vehicle.plate)}</div>
        </div>
        <div class="list-card-side">
          <div class="mini-state">${escapeHtml(vehicle.state)}</div>
          <div class="mini-health">${escapeHtml(vehicle.engine)}%</div>
        </div>
      </button>
    `;
  }).join('');

  document.querySelectorAll('.list-card').forEach((card) => {
    card.addEventListener('click', () => {
      selectedIndex = Number(card.dataset.index || 0);
      renderVehicleList();
      renderPreview();
    });
  });
}

function renderPreview() {
  const vehicle = getSelectedVehicle();
  if (!vehicle) return;

  previewImage.src = vehicle.image;
  previewImage.onerror = function() {
    this.onerror = null;
    this.src = 'img/placeholder.svg';
  };

  previewName.textContent = vehicle.name;
  previewCustomName.textContent = vehicle.customName && vehicle.customName.trim() !== '' ? vehicle.customName : '';
  previewState.textContent = vehicle.state;
  previewPlate.textContent = vehicle.plate;
  previewModel.textContent = vehicle.model;
  previewFuel.textContent = `${vehicle.fuel}%`;
  previewEngine.textContent = `${vehicle.engine}%`;
  previewBody.textContent = `${vehicle.body}%`;
  previewNote.textContent = vehicle.garageNote || '';

  spawnBtn.textContent = vehicle.canSpawn ? t('ui.actions.take_out', 'Take Out') : t('ui.actions.already_out', 'Vehicle Already Outside');
  spawnBtn.disabled = !vehicle.canSpawn;
}

function filterVehicles() {
  const query = searchInput.value.trim().toLowerCase();
  filteredVehicles = allVehicles.filter((vehicle) => {
    const bag = [vehicle.name, vehicle.customName, vehicle.plate, vehicle.model, vehicle.state]
      .filter(Boolean)
      .join(' ')
      .toLowerCase();
    return bag.includes(query);
  });

  selectedIndex = 0;
  renderVehicleList();
  if (filteredVehicles.length) renderPreview();
}

function applyLocale() {
  eyebrow.textContent = t('ui.eyebrow', 'Main Garage');
  searchInput.placeholder = t('ui.search_placeholder', 'Search vehicle...');
  emptyTitle.textContent = t('ui.no_vehicles', 'No vehicles found');
  emptyDesc.textContent = t('ui.no_vehicles_desc', 'No vehicles are registered for this garage.');
  renameBtn.textContent = t('ui.actions.rename', 'Rename');
  renameSave.textContent = t('ui.actions.save', 'Save');
  renameCancel.textContent = t('ui.actions.cancel', 'Cancel');
  renameTitle.textContent = t('ui.rename_modal.title', 'Edit Vehicle Name');
  renameDesc.textContent = t('ui.rename_modal.description', 'Set a custom vehicle name.');
  renameInput.placeholder = t('ui.rename_modal.placeholder', 'Boss Ride');
  labelPlate.textContent = t('ui.labels.plate', 'Plate');
  labelVehicleName.textContent = t('ui.labels.vehicle_name', 'Vehicle Name');
  labelFuel.textContent = t('ui.stats.fuel', 'Fuel');
  labelEngine.textContent = t('ui.stats.engine', 'Engine');
  labelBody.textContent = t('ui.stats.body', 'Body');
}

function openRenameModal() {
  const vehicle = getSelectedVehicle();
  if (!vehicle) return;
  renameInput.value = vehicle.customName || '';
  renameModal.classList.remove('hidden');
  renameInput.focus();
}

function closeRenameModal() {
  renameModal.classList.add('hidden');
}

window.addEventListener('message', (event) => {
  const data = event.data;
  if (!data || !data.action) return;

  if (data.action === 'open') {
    locale = data.locale || {};
    applyLocale();
    app.classList.remove('hidden');
    garageTitle.textContent = data.garageLabel || 'Garage';
    allVehicles = data.vehicles || [];
    filteredVehicles = [...allVehicles];
    selectedIndex = 0;
    renderVehicleList();
    if (filteredVehicles.length) renderPreview();
  }

  if (data.action === 'close') {
    app.classList.add('hidden');
    closeRenameModal();
    searchInput.value = '';
  }
});

spawnBtn.addEventListener('click', () => {
  const vehicle = getSelectedVehicle();
  if (!vehicle || !vehicle.canSpawn) return;
  post('spawnVehicle', { plate: vehicle.plate });
});

renameBtn.addEventListener('click', openRenameModal);
renameCancel.addEventListener('click', closeRenameModal);
renameSave.addEventListener('click', async () => {
  const vehicle = getSelectedVehicle();
  if (!vehicle) return;
  const response = await post('saveVehicleName', { plate: vehicle.plate, name: renameInput.value.trim() });
  if (response && response.ok) {
    vehicle.customName = renameInput.value.trim();
    renderVehicleList();
    renderPreview();
    closeRenameModal();
  }
});

searchInput.addEventListener('input', filterVehicles);
closeBtn.addEventListener('click', () => post('close'));
document.addEventListener('keydown', (event) => {
  if (event.key === 'Escape') {
    if (!renameModal.classList.contains('hidden')) {
      closeRenameModal();
    } else {
      post('close');
    }
  }
});
