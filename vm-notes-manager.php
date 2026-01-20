<?php
/*
 * Plugin Name:       Notes Manager
 * Description:       Manage your notes efficiently within WordPress.
 * Version:           1.0.0
 * Author:            Vasilis Manthos
 * Author URI:        https://author.example.com/
 * License:           GPL v2 or later
 * License URI:       https://www.gnu.org/licenses/gpl-2.0.html
 * Text Domain:       vm-notes-manager
 * Domain Path:       /languages
 */

// If this file is called directly, abort.
defined( 'ABSPATH' ) || exit;


// Define plugin constants.
define( 'VM_NOTES_MANAGER_VERSION', '1.0.0' );
define( 'VM_NOTES_MANAGER_FILE', __FILE__ );
define( 'VM_NOTES_MANAGER_PLUGIN_DIR', plugin_dir_path( __FILE__ ) );
define( 'VM_NOTES_MANAGER_PLUGIN_URL', plugin_dir_url( __FILE__ ) );
define( 'VM_NOTES_BASENAME', plugin_basename( __FILE__ ) );

// Include the main plugin class.
require_once VM_NOTES_MANAGER_PLUGIN_DIR . 'includes/Core/class-plugin.php';

// Initialize the plugin.
$vm_notes_manager = \VM_Notes_Manager\Core\Plugin::get_instance();
