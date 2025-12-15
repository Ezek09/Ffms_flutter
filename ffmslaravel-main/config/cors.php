<?php

return [

    /*
    |--------------------------------------------------------------------------
    | Cross-Origin Resource Sharing (CORS) Configuration
    |--------------------------------------------------------------------------
    |
    | Here you may configure your settings for cross-origin resource sharing
    | or "CORS". This determines what cross-origin operations may execute
    | in web browsers. You are free to adjust these settings as needed.
    |
    | For development, we allow all origins. For production, replace '*' with
    | specific allowed domains.
    |
    */

    // Paths that CORS applies to
    'paths' => ['api/*', 'sanctum/csrf-cookie'],

    // Allowed HTTP methods
    'allowed_methods' => ['*'],

    // Allowed origins (set to * for dev)
    'allowed_origins' => ['*'],

    // You can also allow all subdomains dynamically
    'allowed_origins_patterns' => [],

    // Allowed headers
    'allowed_headers' => ['*'],

    // Headers exposed to the client
    'exposed_headers' => [],

    // Cache preflight requests for this many seconds
    'max_age' => 0,

    // Whether to support credentials (cookies, auth headers)
    'supports_credentials' => true,

];
