const app = document.getElementById('app');
const closeBtn = document.getElementById('closeBtn');
const eventCard = document.getElementById('eventCard');
const eventTitle = document.getElementById('eventTitle');
const eventLabel = document.getElementById('eventLabel');
const eventTimer = document.getElementById('eventTimer');
const eventCardCayo = document.getElementById('eventCardCayo');
const eventTitleCayo = document.getElementById('eventTitleCayo');
const eventLabelCayo = document.getElementById('eventLabelCayo');
const eventTimerCayo = document.getElementById('eventTimerCayo');
const eventCardHarbor = document.getElementById('eventCardHarbor');
const eventTitleHarbor = document.getElementById('eventTitleHarbor');
const eventLabelHarbor = document.getElementById('eventLabelHarbor');
const eventTimerHarbor = document.getElementById('eventTimerHarbor');
const eventCardMoney = document.getElementById('eventCardMoney');
const eventTitleMoney = document.getElementById('eventTitleMoney');
const eventLabelMoney = document.getElementById('eventLabelMoney');
const eventTimerMoney = document.getElementById('eventTimerMoney');
const eventCardBusiness = document.getElementById('eventCardBusiness');
const eventTitleBusiness = document.getElementById('eventTitleBusiness');
const eventLabelBusiness = document.getElementById('eventLabelBusiness');
const eventTimerBusiness = document.getElementById('eventTimerBusiness');
const eventImageBusiness = document.getElementById('eventImageBusiness');
const eventLocationBusiness = document.getElementById('eventLocationBusiness');
const eventCardRacer = document.getElementById('eventCardRacer');
const eventTitleRacer = document.getElementById('eventTitleRacer');
const eventLabelRacer = document.getElementById('eventLabelRacer');
const eventTimerRacer = document.getElementById('eventTimerRacer');
const eventCardRevolver = document.getElementById('eventCardRevolver');
const eventTitleRevolver = document.getElementById('eventTitleRevolver');
const eventLabelRevolver = document.getElementById('eventLabelRevolver');
const eventTimerRevolver = document.getElementById('eventTimerRevolver');
const actionModal = document.getElementById('actionModal');
const modalTitle = document.getElementById('modalTitle');
const modalBusinessImage = document.getElementById('modalBusinessImage');
const modalLocationImage = document.getElementById('modalLocationImage');
const modalBusinessId = document.getElementById('modalBusinessId');
const modalLocationTitle = document.getElementById('modalLocationTitle');
const setWaypointBtn = document.getElementById('setWaypointBtn');
const closeModalBtn = document.getElementById('closeModalBtn');
const revolverHud = document.getElementById('revolverHud');
const revolverHudText = document.getElementById('revolverHudText');
const revolverLeave = document.getElementById('revolverLeave');
const revolverLeaveYes = document.getElementById('revolverLeaveYes');
const revolverLeaveNo = document.getElementById('revolverLeaveNo');
const worldUI = document.getElementById('worldUI');
const placeUI = document.getElementById('placeUI');
const stealUI = document.getElementById('stealUI');
const cayoTimer = document.getElementById('cayoTimer');
const cayoTimerValue = document.getElementById('cayoTimerValue');
const cayoLeave = document.getElementById('cayoLeave');
const cayoLeaveYes = document.getElementById('cayoLeaveYes');
const cayoLeaveNo = document.getElementById('cayoLeaveNo');
const harborEnter = document.getElementById('harborEnter');
const harborEnterYes = document.getElementById('harborEnterYes');
const harborEnterNo = document.getElementById('harborEnterNo');
const harborHud = document.getElementById('harborHud');
const harborTitle = document.getElementById('harborTitle');
const harborList = document.getElementById('harborList');
const harborTimer = document.getElementById('harborTimer');

let isActive = false;
let isRacerActive = false;
let remaining = 0;
let timerId = null;
let isCayoActive = false;
let remainingCayo = 0;
let timerIdCayo = null;
let isHarborActive = false;
let remainingHarbor = 0;
let timerIdHarbor = null;
let isMoneyActive = false;
let remainingMoney = 0;
let timerIdMoney = null;
let isBusinessActive = false;
let remainingBusiness = 0;
let timerIdBusiness = null;
let remainingRacer = 0;
let timerIdRacer = null;
let remainingRevolver = 0;
let timerIdRevolver = null;
let modalEvent = 'Airdrop';
let isRevolverActive = false;
let businessMeta = {};

function setVisible(open) {
  app.classList.toggle('hidden', !open);
}

function setModal(open) {
  actionModal.classList.toggle('hidden', !open);
}

function formatTimer(seconds) {
  if (seconds <= 0) {
    return '0 h 0 m 0 s';
  }
  const hrs = Math.floor(seconds / 3600);
  const mins = Math.floor((seconds % 3600) / 60);
  const secs = Math.floor(seconds % 60);
  return `${hrs} h ${mins} m ${secs} s`;
}

function tickTimer() {
  clearInterval(timerId);
  timerId = setInterval(() => {
    remaining -= 1;
    if (remaining <= 0) {
      remaining = 0;
      clearInterval(timerId);
    }
    eventTimer.textContent = formatTimer(remaining);
  }, 1000);
}

function tickRacerTimer() {
  clearInterval(timerIdRacer);
  timerIdRacer = setInterval(() => {
    remainingRacer -= 1;
    if (remainingRacer <= 0) {
      remainingRacer = 0;
      clearInterval(timerIdRacer);
    }
    eventTimerRacer.textContent = formatTimer(remainingRacer);
  }, 1000);
}

function tickCayoTimer() {
  clearInterval(timerIdCayo);
  timerIdCayo = setInterval(() => {
    remainingCayo -= 1;
    if (remainingCayo <= 0) {
      remainingCayo = 0;
      clearInterval(timerIdCayo);
    }
    eventTimerCayo.textContent = formatTimer(remainingCayo);
  }, 1000);
}

function tickHarborTimer() {
  clearInterval(timerIdHarbor);
  timerIdHarbor = setInterval(() => {
    remainingHarbor -= 1;
    if (remainingHarbor <= 0) {
      remainingHarbor = 0;
      clearInterval(timerIdHarbor);
    }
    eventTimerHarbor.textContent = formatTimer(remainingHarbor);
  }, 1000);
}

function tickMoneyTimer() {
  clearInterval(timerIdMoney);
  timerIdMoney = setInterval(() => {
    remainingMoney -= 1;
    if (remainingMoney <= 0) {
      remainingMoney = 0;
      clearInterval(timerIdMoney);
    }
    eventTimerMoney.textContent = formatTimer(remainingMoney);
  }, 1000);
}

function tickBusinessTimer() {
  clearInterval(timerIdBusiness);
  timerIdBusiness = setInterval(() => {
    remainingBusiness -= 1;
    if (remainingBusiness <= 0) {
      remainingBusiness = 0;
      clearInterval(timerIdBusiness);
    }
    eventTimerBusiness.textContent = formatTimer(remainingBusiness);
  }, 1000);
}

function tickRevolverTimer() {
  clearInterval(timerIdRevolver);
  timerIdRevolver = setInterval(() => {
    remainingRevolver -= 1;
    if (remainingRevolver <= 0) {
      remainingRevolver = 0;
      clearInterval(timerIdRevolver);
    }
    eventTimerRevolver.textContent = formatTimer(remainingRevolver);
  }, 1000);
}

function applyState(data) {
  isActive = Boolean(data.active);
  remaining = Number.isFinite(data.seconds) ? data.seconds : 0;
  eventCard.classList.toggle('inactive', !isActive);
  if (isActive) {
    eventLabel.textContent = 'Event active';
    eventTimer.textContent = '';
    eventTimer.classList.add('hidden');
    clearInterval(timerId);
  } else {
    eventLabel.textContent = 'Start of the event';
    eventTimer.classList.remove('hidden');
    eventTimer.textContent = formatTimer(remaining);
    if (remaining > 0) {
      tickTimer();
    } else {
      clearInterval(timerId);
    }
  }

  if (data.money) {
    eventTitleMoney.textContent = data.money.title || 'Capture of the money printing machine';
    isMoneyActive = Boolean(data.money.active);
    remainingMoney = Number.isFinite(data.money.seconds) ? data.money.seconds : 0;
    if (isMoneyActive) {
      eventLabelMoney.textContent = 'Event active';
      eventTimerMoney.textContent = '';
      eventTimerMoney.classList.add('hidden');
      clearInterval(timerIdMoney);
    } else {
      eventLabelMoney.textContent = 'Start of the event';
      eventTimerMoney.classList.remove('hidden');
      eventTimerMoney.textContent = formatTimer(remainingMoney);
      if (remainingMoney > 0) {
        tickMoneyTimer();
      } else {
        clearInterval(timerIdMoney);
      }
    }
    eventCardMoney.classList.toggle('inactive', !isMoneyActive);
  }

  if (data.business) {
    businessMeta = data.business;
    if (!businessMeta.businessId) {
      businessMeta.businessId = businessMeta.businessName || businessMeta.title || '';
    }
    eventTitleBusiness.textContent = data.business.businessName || data.business.title || 'War for business';
    isBusinessActive = Boolean(data.business.active);
    remainingBusiness = Number.isFinite(data.business.seconds) ? data.business.seconds : 0;
    eventLocationBusiness.textContent = data.business.locationTitle || 'Location';
    if (data.business.businessImage) {
      eventImageBusiness.src = data.business.businessImage;
    } else {
      eventImageBusiness.src = 'img/airdrop.svg';
    }
    if (isBusinessActive) {
      eventLabelBusiness.textContent = 'Event active';
    } else {
      eventLabelBusiness.textContent = 'Start of the event';
    }
    eventTimerBusiness.classList.remove('hidden');
    eventTimerBusiness.textContent = formatTimer(remainingBusiness);
    if (remainingBusiness > 0) {
      tickBusinessTimer();
    } else {
      clearInterval(timerIdBusiness);
    }
    eventCardBusiness.classList.toggle('inactive', !isBusinessActive);
  }

  if (data.cayo) {
    eventTitleCayo.textContent = data.cayo.title || 'Seizure of outposts on Cayo Perico';
    isCayoActive = Boolean(data.cayo.active);
    remainingCayo = Number.isFinite(data.cayo.seconds) ? data.cayo.seconds : 0;
    if (isCayoActive) {
      eventLabelCayo.textContent = 'Event active';
      eventTimerCayo.textContent = '';
      eventTimerCayo.classList.add('hidden');
      clearInterval(timerIdCayo);
    } else {
      eventLabelCayo.textContent = 'Start of the event';
      eventTimerCayo.classList.remove('hidden');
      eventTimerCayo.textContent = formatTimer(remainingCayo);
      if (remainingCayo > 0) {
        tickCayoTimer();
      } else {
        clearInterval(timerIdCayo);
      }
    }
    eventCardCayo.classList.toggle('inactive', !isCayoActive);
  }

  if (data.harbor) {
    eventTitleHarbor.textContent = data.harbor.title || 'Harbor attack';
    isHarborActive = Boolean(data.harbor.active);
    remainingHarbor = Number.isFinite(data.harbor.seconds) ? data.harbor.seconds : 0;
    if (isHarborActive) {
      eventLabelHarbor.textContent = 'Event active';
      eventTimerHarbor.textContent = '';
      eventTimerHarbor.classList.add('hidden');
      clearInterval(timerIdHarbor);
    } else {
      eventLabelHarbor.textContent = 'Start of the event';
      eventTimerHarbor.classList.remove('hidden');
      eventTimerHarbor.textContent = formatTimer(remainingHarbor);
      if (remainingHarbor > 0) {
        tickHarborTimer();
      } else {
        clearInterval(timerIdHarbor);
      }
    }
    eventCardHarbor.classList.toggle('inactive', !isHarborActive);
  }

  if (data.racer) {
    eventTitleRacer.textContent = data.racer.title || 'The Mad Racer';
    isRacerActive = Boolean(data.racer.active);
    remainingRacer = Number.isFinite(data.racer.seconds) ? data.racer.seconds : 0;
    if (isRacerActive) {
      eventLabelRacer.textContent = 'Event active';
      eventTimerRacer.textContent = '';
      eventTimerRacer.classList.add('hidden');
      clearInterval(timerIdRacer);
    } else {
      eventLabelRacer.textContent = 'Start of the event';
      eventTimerRacer.classList.remove('hidden');
      eventTimerRacer.textContent = formatTimer(remainingRacer);
      if (remainingRacer > 0) {
        tickRacerTimer();
      } else {
        clearInterval(timerIdRacer);
      }
    }
    eventCardRacer.classList.toggle('inactive', !isRacerActive);
  }

  if (data.revolver) {
    eventTitleRevolver.textContent = data.revolver.title || 'Revolver King';
    isRevolverActive = Boolean(data.revolver.active);
    remainingRevolver = Number.isFinite(data.revolver.seconds) ? data.revolver.seconds : 30;
    if (isRevolverActive) {
      eventLabelRevolver.textContent = 'Event active';
      eventTimerRevolver.textContent = '';
      eventTimerRevolver.classList.add('hidden');
      clearInterval(timerIdRevolver);
    } else {
      eventLabelRevolver.textContent = 'Start of the event';
      eventTimerRevolver.classList.remove('hidden');
      eventTimerRevolver.textContent = formatTimer(remainingRevolver);
      if (remainingRevolver > 0) {
        tickRevolverTimer();
      } else {
        clearInterval(timerIdRevolver);
      }
    }
    eventCardRevolver.classList.toggle('inactive', !isRevolverActive);
  }
}

function closeUi() {
  fetch(`https://${GetParentResourceName()}/close`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json; charset=UTF-8',
    },
    body: JSON.stringify({}),
  }).catch(() => {});
}

window.addEventListener('message', (event) => {
  const data = event.data || {};
  if (data.action === 'open') {
    if (data.event) {
      eventTitle.textContent = data.event.title || 'Airdrop';
      applyState(data.event);
    }
    setVisible(true);
  }
  if (data.action === 'close') {
    setVisible(false);
    setModal(false);
  }
  if (data.action === 'state' && data.event) {
    applyState(data.event);
  }
  if (data.action === 'revolverHud') {
    const show = data.show !== undefined ? Boolean(data.show) : Boolean(data.active);
    revolverHud.classList.toggle('hidden', !show);
    if (!show) {
      return;
    }
    const joined = Number.isFinite(data.joined) ? data.joined : 0;
    const needed = Number.isFinite(data.needed) ? data.needed : 2;
    if (data.phase === 'countdown') {
      const countdown = Number.isFinite(data.countdown) ? data.countdown : 0;
      revolverHudText.textContent = `Revolver King: ${joined}/${needed} • ${countdown}s`;
    } else if (data.phase === 'waiting') {
      revolverHudText.textContent = `Revolver King: ${joined}/${needed} • Waiting`;
    }
  }
  if (data.action === 'revolverLeave') {
    const show = Boolean(data.show);
    revolverLeave.classList.toggle('hidden', !show);
  }
  if (data.action === 'cayoLeave') {
    const show = Boolean(data.show);
    cayoLeave.classList.toggle('hidden', !show);
  }
  if (data.action === 'harborEnter') {
    const show = Boolean(data.show);
    harborEnter.classList.toggle('hidden', !show);
  }
  if (data.action === 'harborHud') {
    const show = Boolean(data.show);
    harborHud.classList.toggle('hidden', !show);
    if (show && Array.isArray(data.families)) {
      harborTitle.textContent = 'The Battle of the Harbor';
      harborTimer.classList.remove('hidden');
      harborList.innerHTML = '';
      data.families.forEach((family) => {
        const row = document.createElement('div');
        row.className = 'harbor-row';
        const badge = document.createElement('div');
        badge.className = 'harbor-badge';
        badge.textContent = family.count;
        const name = document.createElement('div');
        name.className = 'harbor-name';
        name.textContent = family.name;
        row.appendChild(badge);
        row.appendChild(name);
        harborList.appendChild(row);
      });
    }
  }
  if (data.action === 'businessHud') {
    const show = Boolean(data.show);
    harborHud.classList.toggle('hidden', !show);
    if (show && Array.isArray(data.families)) {
      const businessTitle = data.title || 'Business War';
      const locationTitle = data.locationTitle ? ` - ${data.locationTitle}` : '';
      harborTitle.textContent = `${businessTitle}${locationTitle}`;
      harborTimer.classList.remove('hidden');
      harborList.innerHTML = '';
      data.families.forEach((family) => {
        const row = document.createElement('div');
        row.className = 'harbor-row';
        const badge = document.createElement('div');
        badge.className = 'harbor-badge';
        badge.textContent = family.points;
        const name = document.createElement('div');
        name.className = 'harbor-name';
        name.textContent = family.name;
        row.appendChild(badge);
        row.appendChild(name);
        harborList.appendChild(row);
      });
    }
  }
  if (data.action === 'businessHudTimer') {
    const seconds = Number.isFinite(data.seconds) ? data.seconds : 0;
    const mins = Math.floor(seconds / 60);
    const secs = Math.floor(seconds % 60);
    harborTimer.textContent = `${mins}:${secs.toString().padStart(2, '0')}`;
  }
  if (data.action === 'updateWorldUI') {
    const show = Boolean(data.visible);
    worldUI.classList.toggle('hidden', !show);
    if (show) {
      worldUI.style.left = `${data.x}px`;
      worldUI.style.top = `${data.y}px`;
      worldUI.style.transform = `translate(-50%, -50%) scale(${data.scale || 1})`;
    }
  }
  if (data.action === 'updatePlaceUI') {
    const show = Boolean(data.visible);
    placeUI.classList.toggle('hidden', !show);
    if (show) {
      placeUI.style.left = `${data.x}px`;
      placeUI.style.top = `${data.y}px`;
      placeUI.style.transform = `translate(-50%, -50%) scale(${data.scale || 1})`;
    }
  }
  if (data.action === 'updateStealUI') {
    const show = Boolean(data.visible);
    stealUI.classList.toggle('hidden', !show);
    if (show) {
      stealUI.style.left = `${data.x}px`;
      stealUI.style.top = `${data.y}px`;
      stealUI.style.transform = `translate(-50%, -50%) scale(${data.scale || 1})`;
    }
  }
  if (data.action === 'cayoTimer') {
    const show = Boolean(data.show);
    cayoTimer.classList.toggle('hidden', !show);
    if (show) {
      const seconds = Number.isFinite(data.seconds) ? data.seconds : 0;
      const mins = Math.floor(seconds / 60);
      const secs = Math.floor(seconds % 60);
      cayoTimerValue.textContent = `${mins}:${secs.toString().padStart(2, '0')}`;
      const title = document.querySelector('.cayo-timer-title');
      if (title) {
        title.textContent = 'Outpost';
      }
    }
  }
  if (data.action === 'harborHudTimer') {
    const seconds = Number.isFinite(data.seconds) ? data.seconds : 0;
    const mins = Math.floor(seconds / 60);
    const secs = Math.floor(seconds % 60);
    harborTimer.textContent = `${mins}:${secs.toString().padStart(2, '0')}`;
  }
});

closeBtn.addEventListener('click', closeUi);
eventCard.addEventListener('click', () => {
  if (!isActive) {
    return;
  }
  modalEvent = 'Airdrop';
  modalTitle.textContent = 'Airdrop';
  modalBusinessImage.src = 'img/airdrop.svg';
  modalLocationImage.src = 'img/airdrop.svg';
  if (modalBusinessId) {
    modalBusinessId.textContent = '';
  }
  modalLocationTitle.textContent = '';
  setWaypointBtn.textContent = 'Set Waypoint';
  setModal(true);
});
eventCardHarbor.addEventListener('click', () => {
  if (!isHarborActive) {
    return;
  }
  modalEvent = 'Harbor attack';
  modalTitle.textContent = 'Harbor attack';
  modalBusinessImage.src = 'img/airdrop.svg';
  modalLocationImage.src = 'img/airdrop.svg';
  if (modalBusinessId) {
    modalBusinessId.textContent = '';
  }
  modalLocationTitle.textContent = '';
  setWaypointBtn.textContent = 'Set Waypoint';
  setModal(true);
});
eventCardCayo.addEventListener('click', () => {
  if (!isCayoActive) {
    return;
  }
  modalEvent = 'Seizure of outposts on Cayo Perico';
  modalTitle.textContent = 'Seizure of outposts on Cayo Perico';
  modalBusinessImage.src = 'img/airdrop.svg';
  modalLocationImage.src = 'img/airdrop.svg';
  if (modalBusinessId) {
    modalBusinessId.textContent = '';
  }
  modalLocationTitle.textContent = '';
  setWaypointBtn.textContent = 'Join';
  setModal(true);
});
eventCardRacer.addEventListener('click', () => {
  if (!isRacerActive) {
    return;
  }
  modalEvent = 'The Mad Racer';
  modalTitle.textContent = 'The Mad Racer';
  modalBusinessImage.src = 'img/airdrop.svg';
  modalLocationImage.src = 'img/airdrop.svg';
  if (modalBusinessId) {
    modalBusinessId.textContent = '';
  }
  modalLocationTitle.textContent = '';
  setWaypointBtn.textContent = 'Set Waypoint';
  setModal(true);
});
eventCardMoney.addEventListener('click', () => {
  if (!isMoneyActive) {
    return;
  }
  modalEvent = 'Capture of the money printing machine';
  modalTitle.textContent = 'Capture of the money printing machine';
  modalBusinessImage.src = 'img/airdrop.svg';
  modalLocationImage.src = 'img/airdrop.svg';
  if (modalBusinessId) {
    modalBusinessId.textContent = '';
  }
  modalLocationTitle.textContent = '';
  setWaypointBtn.textContent = 'Set Waypoint';
  setModal(true);
});
eventCardBusiness.addEventListener('click', () => {
  if (!isBusinessActive) {
    return;
  }
  modalEvent = 'War for business';
  modalTitle.textContent = businessMeta.businessName || 'War for business';
  if (businessMeta.businessImage) {
    modalBusinessImage.src = businessMeta.businessImage;
  } else {
    modalBusinessImage.src = 'img/airdrop.svg';
  }
  if (businessMeta.locationImage) {
    modalLocationImage.src = businessMeta.locationImage;
  } else {
    modalLocationImage.src = 'img/airdrop.svg';
  }
  if (modalBusinessId) {
    modalBusinessId.textContent = '';
  }
  modalLocationTitle.textContent = `Location: ${businessMeta.locationTitle || 'N/A'}`;
  setWaypointBtn.textContent = 'Set Waypoint';
  setModal(true);
});
eventCardRevolver.addEventListener('click', () => {
  if (!isRevolverActive) {
    return;
  }
  modalEvent = 'Revolver King';
  modalTitle.textContent = 'Revolver King';
  modalBusinessImage.src = 'img/airdrop.svg';
  modalLocationImage.src = 'img/airdrop.svg';
  if (modalBusinessId) {
    modalBusinessId.textContent = '';
  }
  modalLocationTitle.textContent = '';
  setWaypointBtn.textContent = 'Join';
  setModal(true);
});
closeModalBtn.addEventListener('click', () => {
  setModal(false);
});
setWaypointBtn.addEventListener('click', () => {
  if (modalEvent === 'Airdrop' && !isActive) {
    return;
  }
  if (modalEvent === 'Harbor attack' && !isHarborActive) {
    return;
  }
  if (modalEvent === 'Seizure of outposts on Cayo Perico' && !isCayoActive) {
    return;
  }
  if (modalEvent === 'Capture of the money printing machine' && !isMoneyActive) {
    return;
  }
  if (modalEvent === 'The Mad Racer' && !isRacerActive) {
    return;
  }
  if (modalEvent === 'Revolver King' && !isRevolverActive) {
    return;
  }
  if (modalEvent === 'War for business' && !isBusinessActive) {
    return;
  }
  fetch(`https://${GetParentResourceName()}/setWaypoint`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json; charset=UTF-8',
    },
    body: JSON.stringify({ event: modalEvent }),
  }).catch(() => {});
  setModal(false);
  closeUi();
});
window.addEventListener('keydown', (e) => {
  if (e.key === 'Escape') {
    if (!revolverLeave.classList.contains('hidden')) {
      e.preventDefault();
      return;
    }
    if (!cayoLeave.classList.contains('hidden')) {
      e.preventDefault();
      return;
    }
    if (!harborEnter.classList.contains('hidden')) {
      e.preventDefault();
      return;
    }
    if (!actionModal.classList.contains('hidden')) {
      setModal(false);
      return;
    }
    closeUi();
  }
});

revolverLeaveYes.addEventListener('click', () => {
  fetch(`https://${GetParentResourceName()}/revolverLeave`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json; charset=UTF-8',
    },
    body: JSON.stringify({ accept: true }),
  }).catch(() => {});
});
revolverLeaveNo.addEventListener('click', () => {
  fetch(`https://${GetParentResourceName()}/revolverLeave`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json; charset=UTF-8',
    },
    body: JSON.stringify({ accept: false }),
  }).catch(() => {});
});

cayoLeaveYes.addEventListener('click', () => {
  fetch(`https://${GetParentResourceName()}/cayoLeave`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json; charset=UTF-8',
    },
    body: JSON.stringify({ accept: true }),
  }).catch(() => {});
});
cayoLeaveNo.addEventListener('click', () => {
  fetch(`https://${GetParentResourceName()}/cayoLeave`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json; charset=UTF-8',
    },
    body: JSON.stringify({ accept: false }),
  }).catch(() => {});
});

harborEnterYes.addEventListener('click', () => {
  fetch(`https://${GetParentResourceName()}/harborEnter`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json; charset=UTF-8',
    },
    body: JSON.stringify({ accept: true }),
  }).catch(() => {});
});
harborEnterNo.addEventListener('click', () => {
  fetch(`https://${GetParentResourceName()}/harborEnter`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json; charset=UTF-8',
    },
    body: JSON.stringify({ accept: false }),
  }).catch(() => {});
});
