<?php

namespace VM_Notes_Manager\Core;

defined('ABSPATH') || exit;

/*
    * Core Plugin Class
    */
class Plugin {
    
    public static $instance = null;

    private function __construct() {

    }

    private function __clone() {
    }

    public static function get_instance() {
        if( self::$instance === null) {
            $instance = new static();
            return $instance;
        }
    }
}