// ==============================================================================
// EnrollEase Client-Side Email Service (EmailJS Integration)
// ==============================================================================

window.EnrollEaseEmail = (() => {
  // Optional Client-Side EmailJS credentials:
  // If you want the browser to send emails directly without backend configuration,
  // enter your EmailJS IDs below:
  const config = {
    publicKey: '',               // EmailJS Account -> Public Key
    serviceId: '',               // EmailJS Service ID
    templateIdAccountCreated: '',// Template ID for New Account
    templateIdBookingSuccess: '',// Template ID for Booking
    templateIdEnrolled: '',      // Template ID for Enrollment Confirmed
  };

  const isConfigured = () => Boolean(config.publicKey && config.serviceId);

  const init = () => {
    if (window.emailjs && config.publicKey) {
      try {
        emailjs.init({ publicKey: config.publicKey });
      } catch (err) {
        console.warn('[EnrollEase Email] EmailJS init:', err);
      }
    }
  };

  const send = async (templateId, templateParams) => {
    if (!isConfigured() || !templateId) {
      console.log('ℹ️ [EnrollEase Email] Outbound email skipped (EmailJS keys not configured yet). Data:', templateParams);
      return false;
    }
    if (!window.emailjs) {
      console.warn('⚠️ [EnrollEase Email] EmailJS library not loaded.');
      return false;
    }
    try {
      const response = await emailjs.send(config.serviceId, templateId, templateParams);
      console.log('✅ [EnrollEase Email] Email sent successfully!', response.status, response.text);
      return true;
    } catch (error) {
      console.error('❌ [EnrollEase Email] Failed to send email:', error);
      return false;
    }
  };

  return {
    config,
    init,
    sendAccountCreated: async (params) => {
      return send(config.templateIdAccountCreated, {
        to_email: params.email,
        to_name: `${params.firstName || ''} ${params.lastName || ''}`.trim(),
        student_id: params.studentId,
        program: params.program || 'BSIT',
        year_level: params.yearLevel || '3rd Year',
        message: 'Your student account has been created. You can now log in and book your enrollment appointment.'
      });
    },
    sendBookingSuccess: async (params) => {
      return send(config.templateIdBookingSuccess, {
        to_email: params.email,
        to_name: params.name,
        student_id: params.studentId,
        ref_number: params.referenceNumber,
        scheduled_date: params.date,
        scheduled_time: params.time,
        message: `Your enrollment appointment is confirmed for ${params.date} at ${params.time}. Reference: ${params.referenceNumber}.`
      });
    },
    sendEnrolledSuccess: async (params) => {
      return send(config.templateIdEnrolled, {
        to_email: params.email,
        to_name: params.name,
        student_id: params.studentId,
        ref_number: params.referenceNumber || 'N/A',
        message: 'Congratulations! Your enrollment has been verified and you are officially enrolled for 1st Semester A.Y. 2026-2027.'
      });
    }
  };
})();

// Auto-initialize when loaded
if (typeof document !== 'undefined') {
  document.addEventListener('DOMContentLoaded', () => {
    window.EnrollEaseEmail.init();
  });
}
