<?php
declare(strict_types=1);

$_root = getenv('WP_TESTS_DIR') ?: '/tmp/wordpress-tests-lib';

require_once $_root . '/tests/phpunit/includes/functions.php';

tests_add_filter('muplugins_loaded', static function (): void {
    require dirname(__DIR__) . '/vm-notes-manager.php';
});

require $_root . '/tests/phpunit/includes/bootstrap.php';