<?php

$theme = get_stylesheet();
$content = file_get_contents('/usr/local/share/wordpress/home-template.html');

if (false === $content) {
    WP_CLI::error('Could not read the managed home template.');
}

$template = get_block_template($theme . '//home', 'wp_template');

if ($template && 'custom' === $template->source && rtrim($content) === rtrim($template->content)) {
    return;
}

$post = [
    'post_type' => 'wp_template',
    'post_status' => 'publish',
    'post_name' => 'home',
    'post_title' => 'Home',
    'post_content' => $content,
];

if ($template && $template->wp_id) {
    $post['ID'] = $template->wp_id;
    $template_id = wp_update_post($post, true);
} else {
    $template_id = wp_insert_post($post, true);
}

if (is_wp_error($template_id)) {
    WP_CLI::error($template_id->get_error_message());
}

$terms = wp_set_object_terms($template_id, $theme, 'wp_theme');

if (is_wp_error($terms)) {
    WP_CLI::error($terms->get_error_message());
}
