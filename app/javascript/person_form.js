// app/assets/javascripts/person_form.js
// Handles age auto-calculation on person forms

(function() {
  'use strict';

  function initializePersonForm() {
    const dobInput = document.getElementById('person_date_of_birth');
    const ageInput = document.getElementById('person_age');

    if (!dobInput || !ageInput) {
      console.log('ℹ️ Person form fields not found on this page');
      return;
    }

    console.log('✅ Initializing person form age calculator');

    function calculateAgeFromDob(dobStr) {
      if (!dobStr) return '';
      const dob = new Date(dobStr);
      if (isNaN(dob)) return '';

      const today = new Date();
      let age = today.getFullYear() - dob.getFullYear();
      const monthDiff = today.getMonth() - dob.getMonth();
      if (monthDiff < 0 || (monthDiff === 0 && today.getDate() < dob.getDate())) {
        age--;
      }
      if (age < 0 || age > 150) return '';
      return age;
    }

    const updateAge = () => {
      const age = calculateAgeFromDob(dobInput.value);
      ageInput.value = age === '' ? '' : age;
    };

    dobInput.addEventListener('change', updateAge);
    dobInput.addEventListener('blur', updateAge);

    // Initial calculation if DOB exists but age doesn't
    if (dobInput.value && !ageInput.value) {
      updateAge();
    }
  }

  // Initialize with retry logic
  let initAttempts = 0;
  const MAX_ATTEMPTS = 10;

  function safeInitialize() {
    initAttempts++;
    
    // Check if form fields exist
    const dobInput = document.getElementById('person_date_of_birth');
    if (!dobInput) {
      if (initAttempts < MAX_ATTEMPTS) {
        console.log(`⏳ Person form not yet in DOM, retrying... (attempt ${initAttempts}/${MAX_ATTEMPTS})`);
        setTimeout(safeInitialize, 50);
      } else {
        console.log('ℹ️ Person form not found (user may be on different page)');
      }
      return;
    }
    
    initializePersonForm();
    initAttempts = 0; // Reset for next page load
  }

  // Handle Turbo page loads (Turbo 7+)
  document.addEventListener('turbo:load', function() {
    console.log('🔄 Turbo load detected (person form)');
    setTimeout(safeInitialize, 0);
  });

  // Handle Turbolinks page loads (older Rails apps)
  document.addEventListener('turbolinks:load', function() {
    console.log('🔄 Turbolinks load detected (person form)');
    setTimeout(safeInitialize, 0);
  });

  // Fallback for non-Turbo apps
  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', safeInitialize);
  } else {
    setTimeout(safeInitialize, 0);
  }

})();