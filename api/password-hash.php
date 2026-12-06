<?php
/**
 * Password hashing helper functions
 * Supports Argon2id with bcrypt fallback for older PHP versions
 * 
 * This module provides consistent password hashing across the application
 * with automatic algorithm upgrade from bcrypt to Argon2id.
 */
declare(strict_types=1);

/**
 * Get the best available password hashing algorithm
 * Returns PASSWORD_ARGON2ID if available, otherwise PASSWORD_BCRYPT
 */
function app_password_algo()
{
    // PASSWORD_ARGON2ID was added in PHP 7.2
    if (defined('PASSWORD_ARGON2ID')) {
        return PASSWORD_ARGON2ID;
    }
    return PASSWORD_BCRYPT;
}

/**
 * Get password hashing options based on the selected algorithm
 * Argon2id: memory_cost 19456, time_cost 2, threads 1
 * Bcrypt: cost 12
 */
function app_password_options(): array
{
    $algo = app_password_algo();
    
    if ($algo === PASSWORD_ARGON2ID || $algo === 'argon2id') {
        return [
            'memory_cost' => 19456,
            'time_cost' => 2,
            'threads' => 1,
        ];
    }
    
    return ['cost' => 12];
}

/**
 * Hash a password using the best available algorithm
 */
function app_hash_password(string $password): string
{
    return password_hash($password, app_password_algo(), app_password_options());
}

/**
 * Check if a password hash needs to be rehashed
 * Returns true if the hash uses an older algorithm or outdated options
 */
function app_password_needs_rehash(string $hash): bool
{
    return password_needs_rehash($hash, app_password_algo(), app_password_options());
}
