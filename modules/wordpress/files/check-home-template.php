<?php

$theme = get_stylesheet();
$template = get_block_template($theme . '//home', 'wp_template');
$content = file_get_contents('/usr/local/share/wordpress/home-template.html');

if ($template && 'custom' === $template->source && false !== $content && rtrim($template->content) === rtrim($content)) {
    exit(0);
}

exit(1);
