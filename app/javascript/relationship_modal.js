// app/assets/javascripts/relationship_modal.js
// Enhanced relationship search with detailed results

document.addEventListener('DOMContentLoaded', function() {
  console.log('🚀 Loading relationship modal script...');
  
  const modal = document.getElementById('relationship-modal');
  const addBtn = document.getElementById('add-relationship-btn');
  
  // Exit early if modal doesn't exist (non-admin users)
  if (!modal) {
    console.log('ℹ️ Relationship modal not available (user may not be admin)');
    return;
  }
  
  // CRITICAL: Ensure modal is hidden on page load
  modal.style.display = 'none';
  console.log('🔒 Modal hidden on page load');
  
  // Exit early if add button doesn't exist
  if (!addBtn) {
    console.log('ℹ️ Add relationship button not found');
    return;
  }
  
  const closeBtn = document.querySelector('.modal-close');
  const cancelBtn = document.querySelector('.modal-cancel');
  const searchInput = document.getElementById('person-search');
  const searchResults = document.getElementById('search-results');
  const relatedToField = document.getElementById('related-to-field');
  const selectedDisplay = document.getElementById('selected-person-display');
  const selectedName = document.getElementById('selected-person-name');
  const clearBtn = document.getElementById('clear-selection');
  
  let searchTimeout;
  let currentPersonId = null;
  
  console.log('✅ Modal elements found, setting up event listeners...');
  
  // Get person ID from URL or data attribute
  function getPersonId() {
    // Try to get from data attribute on the add button (most reliable)
    if (addBtn && addBtn.dataset.personId) {
      console.log('📌 Person ID from button data:', addBtn.dataset.personId);
      return addBtn.dataset.personId;
    }
    
    // Try to get from URL: /people/123 or /people/123/edit
    const match = window.location.pathname.match(/\/people\/(\d+)/);
    if (match) {
      console.log('📌 Person ID from URL:', match[1]);
      return match[1];
    }
    
    // Try to get from the form action URL
    const form = document.getElementById('add-relationship-form');
    if (form && form.action) {
      const formMatch = form.action.match(/\/people\/(\d+)/);
      if (formMatch) {
        console.log('📌 Person ID from form action:', formMatch[1]);
        return formMatch[1];
      }
    }
    
    console.error('❌ Could not find person ID');
    console.error('URL:', window.location.pathname);
    console.error('Button:', addBtn);
    return null;
  }
  
  // Open modal
  if (addBtn) {
    console.log('✅ Add button found');
    addBtn.addEventListener('click', function(e) {
      e.preventDefault();
      currentPersonId = getPersonId();
      console.log('🔓 Attempting to open modal for person:', currentPersonId);
      
      if (!currentPersonId) {
        alert('Error: Cannot determine person ID. Please refresh the page.');
        console.error('Cannot find person ID from URL or button data');
        return;
      }
      
      // Show modal using class toggle
      modal.classList.remove('modal-hidden');
      modal.classList.add('modal-visible');
      modal.style.display = 'flex';
      
      console.log('✅ Modal opened');
      
      // Focus search input after a brief delay
      setTimeout(() => {
        if (searchInput) searchInput.focus();
      }, 100);
    });
  } else {
    console.warn('⚠️ Add relationship button not found');
  }
  
  // Close modal
  function closeModal() {
    console.log('🔒 Closing modal');
    
    // Hide modal using class toggle
    modal.classList.remove('modal-visible');
    modal.classList.add('modal-hidden');
    modal.style.display = 'none';
    
    // Reset form
    const form = document.getElementById('add-relationship-form');
    if (form) form.reset();
    
    // Clear search results
    if (searchResults) {
      searchResults.style.display = 'none';
      searchResults.innerHTML = '';
    }
    
    // Hide selected person
    if (selectedDisplay) {
      selectedDisplay.style.display = 'none';
    }
    
    // Clear hidden field
    if (relatedToField) {
      relatedToField.value = '';
    }
    
    // Clear search input
    if (searchInput) {
      searchInput.value = '';
    }
    
    console.log('✅ Modal closed and reset');
  }
  
  if (closeBtn) closeBtn.addEventListener('click', closeModal);
  if (cancelBtn) cancelBtn.addEventListener('click', closeModal);
  
  // Close on outside click
  if (modal) {
    modal.addEventListener('click', function(e) {
      if (e.target === modal) closeModal();
    });
  }
  
  // Keyboard ESC to close
  document.addEventListener('keydown', function(e) {
    if (e.key === 'Escape' && modal && modal.style.display === 'flex') {
      closeModal();
    }
  });
  
  // Simple search on input
  if (searchInput) {
    console.log('✅ Search input found');
    
    searchInput.addEventListener('input', function() {
      clearTimeout(searchTimeout);
      const query = this.value.trim();
      
      console.log('⌨️ User typed:', query);
      
      if (query.length < 2) {
        searchResults.style.display = 'none';
        searchResults.innerHTML = '';
        return;
      }
      
      // Debounce - wait 300ms after user stops typing
      searchTimeout = setTimeout(function() {
        performSimpleSearch(query);
      }, 300);
    });
  } else {
    console.warn('⚠️ Search input not found');
  }
  
  // SIMPLE SEARCH - Query the person table
  function performSimpleSearch(query) {
    if (!currentPersonId) {
      console.error('❌ No person ID - cannot search');
      showError('Unable to search. Please refresh the page.');
      return;
    }
    
    const url = `/people/${currentPersonId}/relationships/search?type=quick&q=${encodeURIComponent(query)}`;
    console.log('🔍 Searching URL:', url);
    
    // Show loading
    searchResults.innerHTML = '<div class="search-result-item">Searching...</div>';
    searchResults.style.display = 'block';
    
    fetch(url)
      .then(response => {
        console.log('📡 Response status:', response.status);
        console.log('📡 Response headers:', response.headers);
        
        // Try to get response text first to see what's being returned
        return response.text().then(text => {
          console.log('📄 Raw response:', text);
          
          if (!response.ok) {
            // Try to parse as JSON to get error details
            try {
              const errorData = JSON.parse(text);
              throw new Error(errorData.error || `HTTP ${response.status}: ${response.statusText}`);
            } catch (e) {
              throw new Error(`HTTP ${response.status}: ${text.substring(0, 200)}`);
            }
          }
          
          // Parse successful response
          return JSON.parse(text);
        });
      })
      .then(data => {
        console.log('✅ Search response:', data);
        console.log('📦 First result:', data.results[0]);
        
        if (data.success) {
          if (data.results && data.results.length > 0) {
            displayResults(data.results);
          } else {
            searchResults.innerHTML = '<div class="search-result-item">No people found matching "' + query + '"</div>';
            searchResults.style.display = 'block';
          }
        } else {
          console.error('❌ Search failed:', data.error);
          showError(data.error || 'Search failed');
        }
      })
      .catch(error => {
        console.error('❌ Fetch error:', error);
        showError('Search error: ' + error.message);
      });
  }
  
  // Display results in table format
  function displayResults(results) {
    console.log('📋 Displaying', results.length, 'results');
    console.log('📦 Sample result data:', results[0]); // See what fields we have
    
    let html = `<div class="search-info">✓ Found ${results.length} available person(s) - Click to select</div>`;
    
    html += `
      <div class="table-wrapper">
        <table class="search-results-table">
          <thead>
            <tr>
              <th>Name & Alias</th>
              <th>Status</th>
              <th>Age / Dates</th>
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
      
      // Age and dates
      const age = person.age ? `<strong>${person.age} years</strong>` : '<em>Age unknown</em>';
      const birthInfo = person.date_of_birth ? `<div class="date-info">📅 Born: ${person.date_of_birth}</div>` : '';
      const deathInfo = person.date_of_death ? `<div class="date-info">⚰️ Died: ${person.date_of_death}</div>` : '';
      
      // Full address
      const addressParts = [
        person.street && person.street !== 'UNKNOWN' ? person.street : null,
        person.unit && person.unit !== 'UNKNOWN' ? `Unit ${person.unit}` : null,
        person.city && person.city !== 'UNKNOWN' ? person.city : null,
        person.county && person.county !== 'UNKNOWN' ? `${person.county} County` : null,
        person.state && person.state !== 'UNKNOWN' ? person.state : null,
        person.zip && person.zip !== 'UNKNOWN' ? person.zip : null
      ].filter(x => x);
      
      const address = addressParts.length > 0 
        ? addressParts.join('<br>') 
        : '<em class="no-data">No address</em>';
      
      // Court case details
      const totalCases = person.total_cases || 0;
      let courtInfo = '';
      
      if (totalCases > 0) {
        courtInfo = `<div class="case-summary"><strong>${totalCases} Case(s)</strong></div>`;
        
        if (person.case_roles) {
          courtInfo += `<div class="case-detail">👤 Roles: ${person.case_roles}</div>`;
        }
        
        if (person.court_names) {
          const courts = person.court_names.split(' | ').slice(0, 2).join(', ');
          const moreCount = person.court_names.split(' | ').length - 2;
          courtInfo += `<div class="case-detail">🏛️ ${courts}${moreCount > 0 ? ` +${moreCount} more` : ''}</div>`;
        }
        
        if (person.verdicts) {
          const verdictList = person.verdicts.split(', ').slice(0, 2).join(', ');
          courtInfo += `<div class="case-detail">⚖️ ${verdictList}</div>`;
        }
        
        if (person.accusations) {
          const accusationList = person.accusations.split(', ').slice(0, 2).join(', ');
          const moreAccusations = person.accusations.split(', ').length - 2;
          courtInfo += `<div class="case-detail">📜 ${accusationList}${moreAccusations > 0 ? ` +${moreAccusations} more` : ''}</div>`;
        }
      } else {
        courtInfo = '<em class="no-data">No court cases</em>';
      }
      
      return `
        <tr class="search-result-row" data-id="${person.id}" data-name="${fullName}">
          <td class="name-cell">
            <div class="person-name">${fullName}</div>
            ${alias}
          </td>
          <td class="status-cell">
            <span class="result-status ${statusClass}">${statusText}</span>
          </td>
          <td class="age-cell">
            ${age}
            ${birthInfo}
            ${deathInfo}
          </td>
          <td class="location-cell">
            ${address}
          </td>
          <td class="cases-cell">
            ${courtInfo}
          </td>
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
    
    // Add click handlers to table rows
    const rows = document.querySelectorAll('.search-result-row[data-id]');
    console.log('🖱️ Adding click handlers to', rows.length, 'rows');
    
    rows.forEach(row => {
      row.addEventListener('click', function() {
        // Highlight selected row briefly
        this.style.background = '#d4edda';
        setTimeout(() => {
          const id = this.dataset.id;
          const name = this.dataset.name;
          console.log('👤 Selected person:', { id, name });
          selectPerson(id, name);
        }, 150);
      });
    });
  }
  
  // Show error
  function showError(message) {
    console.error('💥 Showing error:', message);
    searchResults.innerHTML = `<div class="search-result-item search-error">${message}</div>`;
    searchResults.style.display = 'block';
  }
  
  // Select person
  function selectPerson(id, name) {
    console.log('✅ Setting selected person:', { id, name });
    relatedToField.value = id;
    selectedName.textContent = name;
    selectedDisplay.style.display = 'flex';
    searchResults.style.display = 'none';
    searchInput.value = '';
    
    console.log('✓ Hidden field value:', relatedToField.value);
  }
  
  // Clear selection
  if (clearBtn) {
    clearBtn.addEventListener('click', function() {
      console.log('🗑️ Clearing selection');
      relatedToField.value = '';
      selectedDisplay.style.display = 'none';
    });
  }
  
  console.log('✅ Relationship modal script fully loaded');
});