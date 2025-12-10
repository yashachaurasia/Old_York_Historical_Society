// app/assets/javascripts/court_case_modals.js
// Manages modals for adding participants, accusations, citations, and judgements

function initializeCourtCaseModals() {
  console.log('⚖️ Court case modals script loaded');
  
  // CRITICAL: Hide all modals on page load
  const allModals = document.querySelectorAll('.modal');
  allModals.forEach(modal => {
    modal.style.display = 'none';
    modal.classList.add('modal-hidden');
    modal.classList.remove('modal-visible');
  });
  console.log(`🔒 Hidden ${allModals.length} modals on page load`);
  
  // Get all modal trigger buttons
  const modalTriggers = document.querySelectorAll('[data-modal]');
  
  if (modalTriggers.length === 0) {
    console.log('ℹ️ No modal triggers found');
    return;
  }
  
  console.log(`📋 Found ${modalTriggers.length} modal triggers`);
  
  // Set up click handlers for modal triggers
  modalTriggers.forEach(trigger => {
    trigger.addEventListener('click', function(e) {
      e.preventDefault();
      const modalType = this.dataset.modal;
      console.log(`🔓 Opening ${modalType} modal`);
      openModal(modalType);
    });
  });
  
  // Open modal by type
  function openModal(type) {
    const modal = document.getElementById(`${type}-modal`);
    if (modal) {
      modal.classList.remove('modal-hidden');
      modal.classList.add('modal-visible');
      modal.style.display = 'flex';
      
      console.log(`✅ Opened ${type} modal`);
      
      // Focus first input
      const firstInput = modal.querySelector('input:not([type="hidden"]), select');
      if (firstInput) {
        setTimeout(() => firstInput.focus(), 100);
      }
    } else {
      console.error(`❌ Modal not found: ${type}-modal`);
    }
  }
  
  // Close modal
  function closeModal(modal) {
    modal.classList.remove('modal-visible');
    modal.classList.add('modal-hidden');
    modal.style.display = 'none';
    
    console.log('🔒 Modal closed');
    
    // Reset form if exists
    const form = modal.querySelector('form');
    if (form) form.reset();
    
    // Clear any search results or selections
    const searchResults = modal.querySelector('.search-results-dropdown');
    if (searchResults) {
      searchResults.style.display = 'none';
      searchResults.innerHTML = '';
    }
    
    const selectedDisplay = modal.querySelector('.selected-person-box');
    if (selectedDisplay) {
      selectedDisplay.style.display = 'none';
    }
  }
  
  // Close button handlers
  document.querySelectorAll('.modal-close, .modal-cancel').forEach(btn => {
    btn.addEventListener('click', function(e) {
      e.preventDefault();
      const modal = this.closest('.modal');
      if (modal) closeModal(modal);
    });
  });
  
  // Close on outside click
  document.addEventListener('click', function(e) {
    if (e.target.classList.contains('modal') && e.target.classList.contains('modal-visible')) {
      closeModal(e.target);
    }
  });
  
  // ESC key to close
  document.addEventListener('keydown', function(e) {
    if (e.key === 'Escape') {
      const visibleModal = document.querySelector('.modal.modal-visible');
      if (visibleModal) closeModal(visibleModal);
    }
  });
  
  // Person search for participant modal
  setupPersonSearch();
  
  console.log('✅ Court case modals ready');
}

// Person search functionality for participant modal
function setupPersonSearch() {
  const searchInput = document.getElementById('participant-person-search');
  if (!searchInput) {
    console.log('ℹ️ Participant search input not found');
    return;
  }
  
  console.log('✅ Setting up participant person search');
  
  const searchResults = document.getElementById('participant-search-results');
  const personIdField = document.getElementById('participant-person-id');
  const selectedDisplay = document.getElementById('participant-selected-display');
  const selectedName = document.getElementById('participant-selected-name');
  const clearBtn = document.getElementById('participant-clear-selection');
  
  let searchTimeout;
  
  // Get case ID for context
  function getCaseId() {
    const trigger = document.querySelector('[data-modal="participant"]');
    return trigger ? trigger.dataset.caseId : null;
  }
  
  searchInput.addEventListener('input', function() {
    clearTimeout(searchTimeout);
    const query = this.value.trim();
    
    console.log('⌨️ User typed:', query);
    
    if (query.length < 2) {
      searchResults.style.display = 'none';
      searchResults.innerHTML = '';
      return;
    }
    
    searchTimeout = setTimeout(() => {
      performPersonSearch(query);
    }, 300);
  });
  
  // Enhanced person search using participant-specific endpoint
  function performPersonSearch(query) {
    const caseId = getCaseId();
    
    if (!caseId) {
      console.error('❌ No case ID found');
      searchResults.innerHTML = '<div class="search-result-item search-error">Unable to search. Please refresh.</div>';
      searchResults.style.display = 'block';
      return;
    }
    
    const url = `/participations/search?case_id=${caseId}&q=${encodeURIComponent(query)}`;
    console.log('🔍 Searching people for case:', url);
    
    searchResults.innerHTML = '<div class="search-result-item">Searching...</div>';
    searchResults.style.display = 'block';
    
    fetch(url)
      .then(response => {
        if (!response.ok) {
          throw new Error(`HTTP ${response.status}`);
        }
        return response.json();
      })
      .then(data => {
        console.log('✅ Person search results:', data);
        if (data.success && data.results.length > 0) {
          displayPersonResults(data.results);
        } else {
          searchResults.innerHTML = '<div class="search-result-item">No people found</div>';
          searchResults.style.display = 'block';
        }
      })
      .catch(error => {
        console.error('❌ Person search error:', error);
        searchResults.innerHTML = '<div class="search-result-item search-error">Search failed</div>';
        searchResults.style.display = 'block';
      });
  }
  
  // Display person search results in enhanced table format
  function displayPersonResults(results) {
    let html = `<div class="search-info">✓ Found ${results.length} available person(s)</div>`;
    
    html += `
      <div class="table-wrapper">
        <table class="search-results-table">
          <thead>
            <tr>
              <th>Name & Alias</th>
              <th>Status</th>
              <th>Address</th>
              <th>Court History</th>
            </tr>
          </thead>
          <tbody>
    `;
    
    html += results.map(person => {
      // Full name with title, middle, suffix
      const nameParts = [person.title, person.first_name, person.middle_name, person.last_name, person.suffix]
        .filter(x => x && x !== 'NA' && x !== 'UNKNOWN')
        .join(' ');
      const fullName = nameParts || person.full_name || 'Unknown';
      
      // Alias
      const alias = person.alias && person.alias !== 'NA' && person.alias !== 'UNKNOWN' 
        ? `<div class="alias-text">AKA: ${person.alias}</div>` 
        : '';
      
      // Status
      const statusClass = person.deceased ? 'status-deceased' : 'status-living';
      const statusText = person.deceased ? '💀 Deceased' : '✓ Living';
      const age = person.age ? `${person.age} yrs` : '';
      const birthDate = person.date_of_birth ? `<div class="date-info">Born: ${person.date_of_birth}</div>` : '';
      
      // Full address
      const addressParts = [
        person.street && person.street !== 'UNKNOWN' ? person.street : null,
        person.city && person.city !== 'UNKNOWN' ? person.city : null,
        person.state && person.state !== 'UNKNOWN' ? person.state : null
      ].filter(x => x);
      const address = addressParts.length > 0 ? addressParts.join('<br>') : '<em class="no-data">No address</em>';
      
      // Court history
      const totalCases = person.total_cases || 0;
      let courtInfo = '';
      
      if (totalCases > 0) {
        courtInfo = `<div class="case-summary"><strong>${totalCases} Other Case(s)</strong></div>`;
        
        if (person.other_case_roles) {
          courtInfo += `<div class="case-detail">👤 ${person.other_case_roles}</div>`;
        }
        
        if (person.court_names) {
          const courts = person.court_names.split(' | ').slice(0, 2).join(', ');
          const moreCount = person.court_names.split(' | ').length - 2;
          courtInfo += `<div class="case-detail">🏛️ ${courts}${moreCount > 0 ? ` +${moreCount}` : ''}</div>`;
        }
      } else {
        courtInfo = '<em class="no-data">No other cases</em>';
      }
      
      return `
        <tr class="search-result-row" data-id="${person.id}" data-name="${fullName}">
          <td class="name-cell">
            <div class="person-name">${fullName}</div>
            ${alias}
            ${age ? `<div class="age-info">${age}</div>` : ''}
          </td>
          <td class="status-cell">
            <span class="result-status ${statusClass}">${statusText}</span>
            ${birthDate}
          </td>
          <td class="location-cell">${address}</td>
          <td class="cases-cell">${courtInfo}</td>
        </tr>
      `;
    }).join('');
    
    html += `
          </tbody>
        </table>
      </div>
    `;
    
    searchResults.innerHTML = html;
    searchResults.style.display = 'block';
    
    // Add click handlers
    document.querySelectorAll('#participant-search-results .search-result-row[data-id]').forEach(row => {
      row.addEventListener('click', function() {
        row.style.background = '#d4edda';
        setTimeout(() => {
          const id = this.dataset.id;
          const name = this.dataset.name;
          console.log('👤 Selected person:', { id, name });
          selectPerson(id, name);
        }, 150);
      });
    });
  }
  
  // Select person
  function selectPerson(id, name) {
    personIdField.value = id;
    selectedName.textContent = name;
    selectedDisplay.style.display = 'flex';
    searchResults.style.display = 'none';
    searchInput.value = '';
    console.log('✅ Person selected:', id);
  }
  
  // Clear selection
  if (clearBtn) {
    clearBtn.addEventListener('click', function() {
      console.log('🗑️ Clearing participant selection');
      personIdField.value = '';
      selectedDisplay.style.display = 'none';
    });
  }
}

// Initialize with retry logic (max 10 attempts)
let initAttempts = 0;
const MAX_ATTEMPTS = 10;

function safeInitialize() {
  initAttempts++;
  
  // Check if modals exist
  const participantModal = document.getElementById('participant-modal');
  if (!participantModal) {
    if (initAttempts < MAX_ATTEMPTS) {
      console.log(`⏳ Modals not yet in DOM, retrying in 50ms... (attempt ${initAttempts}/${MAX_ATTEMPTS})`);
      setTimeout(safeInitialize, 50);
    } else {
      console.log('ℹ️ Court case modals not found (user may not have access or wrong page)');
    }
    return;
  }
  initializeCourtCaseModals();
}

// Initialize on DOM ready
if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', safeInitialize);
} else {
  setTimeout(safeInitialize, 0);
}

// Handle Turbo page loads
document.addEventListener('turbo:load', function() {
  setTimeout(safeInitialize, 0);
});

document.addEventListener('turbolinks:load', function() {
  setTimeout(safeInitialize, 0);
});