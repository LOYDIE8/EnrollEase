<?php
declare(strict_types=1);

/**
 * EnrollEase Email Configuration (Zero-Composer)
 * 
 * Choose your preferred provider:
 * 1. 'resend'  - Recommended! Free 3,000 emails/mo. Sign up at https://resend.com, get an API key.
 * 2. 'emailjs' - Free 200 emails/mo. Sign up at https://emailjs.com.
 * 3. 'brevo'   - Free 300 emails/day. Sign up at https://brevo.com.
 * 4. 'none'    - Disable outbound email delivery (bookings and registrations still succeed).
 */

return [
    'provider' => 'none', // Change to 'resend', 'emailjs', or 'brevo' when ready

    // === RESEND SETTINGS (Recommended) ===
    // Sign up free at https://resend.com -> API Keys -> Create API Key
    'resend_api_key' => '',
    'from_email' => 'onboarding@resend.dev', // Or your verified domain email
    'from_name' => 'EnrollEase - CTU Daanbantayan',

    // === EMAILJS SETTINGS ===
    // Sign up free at https://emailjs.com
    'emailjs_service_id' => '',
    'emailjs_template_id' => '',
    'emailjs_public_key' => '',
    'emailjs_private_key' => '',

    // === BREVO (SENDINBLUE) SETTINGS ===
    'brevo_api_key' => '',
];
