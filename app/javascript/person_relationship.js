// // app/assets/javascripts/person_relationships.js
// // Handles the relationship modal and person search on person show page

// (function() {
//   'use strict';

//   function initializeRelationshipModal() {
//     const modal = document.getElementById('relationship-modal');
//     const addBtn = document.getElementById('add-relationship-btn');
//     const closeBtn = modal?.querySelector('.modal-close');
//     const cancelBtn = modal?.querySelector('.modal-cancel');
//     const searchInput = document.getElementById('person-search');
//     const searchResults = document.getElementById('search-results');
//     const relatedToField = document.getElementById('related-to-field');
//     const selectedDisplay = document.getElementById('selected-person-display');
//     const selectedNameSpan = document.getElementById('selected-person-name');
//     const clearBtn = document.getElementById('clear-selection');

//     if (!addBtn || !modal) {
//       console.log('ℹ️ Relationship modal not found on this page');
//       return;
//     }

//     console.log('✅ Initializing relationship modal');

//     let searchTimeout;

//     // Open modal
//     addBtn.addEventListener('click', function() {
//       modal.classList.remove('modal-hidden');
//       modal.classList.add('modal-visible');
//       searchInput.value = '';
//       searchResults.innerHTML = '';
//       searchResults.style.display = 'none';
//       relatedToField.value = '';
//       selectedDisplay.classList.add('selected-person-hidden');
//       selectedDisplay.classList.remove('selected-person-visible');
//     });

//     // Close modal handlers
//     function closeModal() {
//       modal.classList.add('modal-hidden');
//       modal.classList.remove('modal-visible');
//     }

//     closeBtn?.addEventListener('click', closeModal);
//     cancelBtn?.addEventListener('click', closeModal);
    
//     modal.addEventListener('click', function(e) {
//       if (e.target === modal) closeModal();
//     });

//     // ESC key to close
//     document.addEventListener('keydown', function(e) {
//       if (e.key === 'Escape' && modal.classList.contains('modal-visible')) {
//         closeModal();
//       }
//     });

//     // Search functionality
//     searchInput?.addEventListener('input', function() {
//       clearTimeout(searchTimeout);
//       const query = this.value.trim();

//       if (query.length < 2) {
//         searchResults.style.display = 'none';
//         return;
//       }

//       searchTimeout = setTimeout(() => {
//         fetch(`/people/search?q=${encodeURIComponent(query)}`)
//           .then(response => response.json())
//           .then(data => {
//             if (data.length === 0) {
//               searchResults.innerHTML = '<div class="search-info">No results found</div>';
//               searchResults.style.display = 'block';
//               return;
//             }

//             let html = '<div class="search-info">Click a person to select</div>';
//             html += '<div class="table-wrapper"><table class="search-results-table"><thead><tr>';
//             html += '<th>Name</th><th>Status</th><th>Age</th><th>Location</th><th>Cases</th>';
//             html += '</tr></thead><tbody>';

//             data.forEach(person => {
//               const fullName = [person.title, person.first_name, person.middle_name, person.last_name, person.suffix]
//                 .filter(x => x && x !== 'UNKNOWN' && x !== 'NA').join(' ');
              
//               const age = person.age || 'Unknown';
//               const dob = person.date_of_birth || 'Unknown';
//               const status = person.deceased ? 'Deceased' : 'Living';
//               const statusClass = person.deceased ? 'status-deceased' : 'status-living';
              
//               const location = [person.city, person.state]
//                 .filter(x => x && x !== 'UNKNOWN').join(', ') || 'Unknown';

//               html += `<tr class="search-result-row" data-person-id="${person.person_id}" data-person-name="${fullName}">`;
//               html += `<td class="name-cell"><span class="person-name">${fullName}</span>`;
//               if (person.alias && person.alias !== 'NA' && person.alias !== 'UNKNOWN') {
//                 html += `<span class="alias-text">aka ${person.alias}</span>`;
//               }
//               html += `</td>`;
//               html += `<td class="status-cell"><span class="result-status ${statusClass}">${status}</span></td>`;
//               html += `<td class="age-cell"><strong>${age} years</strong><span class="date-info">Born: ${dob}</span></td>`;
//               html += `<td class="location-cell">${location}</td>`;
//               html += `<td class="cases-cell"><span class="case-summary"><strong>${person.total_cases || 0}</strong> total cases</span>`;
//               html += `<span class="case-detail">Defendant: ${person.defendant_cases || 0}</span></td>`;
//               html += `</tr>`;
//             });

//             html += '</tbody></table></div>';
//             searchResults.innerHTML = html;
//             searchResults.style.display = 'block';

//             // Attach click handlers to rows
//             document.querySelectorAll('.search-result-row').forEach(row => {
//               row.addEventListener('click', function() {
//                 const personId = this.dataset.personId;
//                 const personName = this.dataset.personName;
                
//                 relatedToField.value = personId;
//                 selectedNameSpan.textContent = personName;
//                 selectedDisplay.classList.remove('selected-person-hidden');
//                 selectedDisplay.classList.add('selected-person-visible');
//                 searchResults.style.display = 'none';
//                 searchInput.value = '';
//               });
//             });
//           })
//           .catch(error => {
//             console.error('Search error:', error);
//             searchResults.innerHTML = '<div class="search-error">Error performing search</div>';
//             searchResults.style.display = 'block';
//           });
//       }, 300);
//     });

//     // Clear selection
//     clearBtn?.addEventListener('click', function() {
//       relatedToField.value = '';
//       selectedDisplay.classList.add('selected-person-hidden');
//       selectedDisplay.classList.remove('selected-person-visible');
//       searchInput.value = '';
//     });
//   }

//   // Initialize with retry logic
//   let initAttempts = 0;
//   const MAX_ATTEMPTS = 10;

//   function safeInitialize() {
//     initAttempts++;
    
//     // Check if modal exists
//     const modal = document.getElementById('relationship-modal');
//     if (!modal) {
//       if (initAttempts < MAX_ATTEMPTS) {
//         console.log(`⏳ Relationship modal not yet in DOM, retrying... (attempt ${initAttempts}/${MAX_ATTEMPTS})`);
//         setTimeout(safeInitialize, 50);
//       } else {
//         console.log('ℹ️ Relationship modal not found (user may be on different page)');
//       }
//       return;
//     }
    
//     initializeRelationshipModal();
//     initAttempts = 0; // Reset for next page load
//   }

//   // Handle Turbo page loads (Turbo 7+)
//   document.addEventListener('turbo:load', function() {
//     console.log('🔄 Turbo load detected (person relationships)');
//     setTimeout(safeInitialize, 0);
//   });

//   // Handle Turbolinks page loads (older Rails apps)
//   document.addEventListener('turbolinks:load', function() {
//     console.log('🔄 Turbolinks load detected (person relationships)');
//     setTimeout(safeInitialize, 0);
//   });

//   // Fallback for non-Turbo apps
//   if (document.readyState === 'loading') {
//     document.addEventListener('DOMContentLoaded', safeInitialize);
//   } else {
//     setTimeout(safeInitialize, 0);
//   }

// })();