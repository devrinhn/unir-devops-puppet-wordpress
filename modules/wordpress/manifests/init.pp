class wordpress {

  $wp_path     = '/var/www/html'
  $wp_url      = 'http://localhost:8080'
  $wp_title       = 'TechOps Solutions'
  $wp_description = 'Innovación, tecnología y transformación digital.'
  $wp_post_title  = 'Soluciones tecnológicas para el sector financiero'
  $wp_post_content = '<h2>Transformación digital FinTech</h2><p>Desarrollamos soluciones tecnológicas orientadas a la modernización de servicios financieros, integrando automatización, seguridad e infraestructura como código para impulsar la eficiencia operativa de organizaciones como FinTech Solutions, S.A.</p><p>Nuestra propuesta tecnológica busca facilitar la implementación de soluciones escalables, reproducibles y orientadas a las necesidades del sector financiero.</p><h2>Expertos en las siguientes tecnologías</h2><ul><li>VirtualBox</li><li>Vagrant</li><li>Ubuntu</li><li>Puppet</li><li>Apache</li><li>PHP</li><li>MySQL</li><li>WordPress</li><li>WP-CLI</li></ul><h2>Beneficios empresariales</h2><ul><li>Reducción de costos operativos.</li><li>Agilidad en el despliegue de aplicaciones.</li><li>Estandarización de entornos tecnológicos.</li><li>Reducción de errores humanos.</li><li>Escalabilidad y continuidad operativa.</li><li>Mayor control y trazabilidad de la infraestructura.</li></ul>'
  $wp_admin    = 'admin_devops'
  $wp_password = 'DevOpsLab2026!'
  $wp_email    = 'admin@example.com'

  $db_name     = 'wordpress'
  $db_user     = 'wordpress_user'
  $db_password = 'WordPressLab2026!'

  # Instalar curl
  package { 'curl':
    ensure => installed,
  }

  # Instalar WP-CLI
  exec { 'install-wp-cli':
    command => '/usr/bin/curl --fail --location --silent --show-error https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar -o /usr/local/bin/wp',
    creates => '/usr/local/bin/wp',
    require => [
      Package['curl'],
      Package['php-cli'],
    ],
  }

  file { '/usr/local/bin/wp':
    ensure  => file,
    owner   => 'root',
    group   => 'root',
    mode    => '0755',
    require => Exec['install-wp-cli'],
  }

  # Descargar WordPress
  exec { 'download-wordpress':
    command => "/usr/local/bin/wp core download --path=${wp_path} --allow-root",
    creates => "${wp_path}/wp-load.php",
    timeout => 300,
    require => [
      File['/usr/local/bin/wp'],
      Package['apache2'],
    ],
  }

  # Generar wp-config.php
  exec { 'configure-wordpress':
    command => "/usr/local/bin/wp config create --path=${wp_path} --dbname=${db_name} --dbuser=${db_user} --dbpass='${db_password}' --dbhost=localhost --dbcharset=utf8mb4 --allow-root",
    creates => "${wp_path}/wp-config.php",
    require => [
      Exec['download-wordpress'],
      Exec['grant-wordpress-privileges'],
      Package['php-mysql'],
    ],
  }

  # Instalar y configurar el primer blog
  exec { 'install-wordpress':
    command => "/usr/local/bin/wp core install --path=${wp_path} --url='${wp_url}' --title='${wp_title}' --admin_user=${wp_admin} --admin_password='${wp_password}' --admin_email=${wp_email} --skip-email --allow-root",
    unless  => "/usr/local/bin/wp core is-installed --path=${wp_path} --allow-root",
    timeout => 300,
    require => Exec['configure-wordpress'],
  }

  # Instalar el paquete oficial antes de activar el locale español
  exec { 'install-spanish-language':
    command => "/usr/local/bin/wp language core install es_ES --path=${wp_path} --allow-root",
    unless  => "/bin/bash -c '/usr/local/bin/wp language core list --status=installed --field=language --path=${wp_path} --allow-root | /usr/bin/grep -Fx es_ES || /usr/local/bin/wp language core list --status=active --field=language --path=${wp_path} --allow-root | /usr/bin/grep -Fx es_ES'",
    provider => shell,
    timeout => 300,
    require => Exec['install-wordpress'],
  }

  exec { 'activate-spanish-language':
    command => "/usr/local/bin/wp language core activate es_ES --path=${wp_path} --allow-root",
    unless  => "/usr/local/bin/wp option get WPLANG --path=${wp_path} --allow-root | /usr/bin/grep -Fx -- 'es_ES'",
    provider => shell,
    require => Exec['install-spanish-language'],
  }

  file { '/usr/local/share/wordpress':
    ensure => directory,
    owner  => 'root',
    group  => 'root',
    mode   => '0755',
  }

  file { '/usr/local/share/wordpress/unir-custom.css':
    ensure  => file,
    source  => 'puppet:///modules/wordpress/unir-custom.css',
    owner   => 'root',
    group   => 'root',
    mode    => '0644',
    require => File['/usr/local/share/wordpress'],
  }

  file { '/usr/local/share/wordpress/home-template.html':
    ensure  => file,
    source  => 'puppet:///modules/wordpress/home-template.html',
    owner   => 'root',
    group   => 'root',
    mode    => '0644',
    require => File['/usr/local/share/wordpress'],
  }

  file { '/usr/local/share/wordpress/apply-home-template.php':
    ensure  => file,
    source  => 'puppet:///modules/wordpress/apply-home-template.php',
    owner   => 'root',
    group   => 'root',
    mode    => '0644',
    require => File['/usr/local/share/wordpress'],
  }

  file { '/usr/local/share/wordpress/check-home-template.php':
    ensure  => file,
    source  => 'puppet:///modules/wordpress/check-home-template.php',
    owner   => 'root',
    group   => 'root',
    mode    => '0644',
    require => File['/usr/local/share/wordpress'],
  }

  exec { 'apply-wordpress-home-template':
    command => '/usr/local/bin/wp eval-file /usr/local/share/wordpress/apply-home-template.php --path=/var/www/html --allow-root',
    unless  => "/usr/local/bin/wp eval-file /usr/local/share/wordpress/check-home-template.php --path=${wp_path} --allow-root",
    provider => shell,
    require => [
      Exec['install-wordpress'],
      File['/usr/local/share/wordpress/home-template.html'],
      File['/usr/local/share/wordpress/apply-home-template.php'],
      File['/usr/local/share/wordpress/check-home-template.php'],
    ],
  }

  # Aplicar CSS mediante el mecanismo de personalización de WordPress
  exec { 'apply-wordpress-custom-css':
    command => "/usr/local/bin/wp eval 'wp_update_custom_css_post(file_get_contents(\"/usr/local/share/wordpress/unir-custom.css\"));' --path=${wp_path} --allow-root",
    unless  => "/usr/local/bin/wp eval 'exit(wp_get_custom_css() === file_get_contents(\"/usr/local/share/wordpress/unir-custom.css\") ? 0 : 1);' --path=${wp_path} --allow-root",
    provider => shell,
    require => [
      Exec['apply-wordpress-home-template'],
      File['/usr/local/share/wordpress/unir-custom.css'],
    ],
  }

  # Mantener los metadatos del sitio sincronizados
  exec { 'configure-wordpress-site':
    command => "/usr/local/bin/wp option update blogname '${wp_title}' --path=${wp_path} --allow-root && /usr/local/bin/wp option update blogdescription '${wp_description}' --path=${wp_path} --allow-root",
    unless  => "/usr/local/bin/wp option get blogname --path=${wp_path} --allow-root | /usr/bin/grep -Fx -- '${wp_title}' && /usr/local/bin/wp option get blogdescription --path=${wp_path} --allow-root | /usr/bin/grep -Fx -- '${wp_description}'",
    provider => shell,
    require => Exec['install-wordpress'],
  }

  # Actualizar la publicación inicial o crearla con un slug estable si falta
  exec { 'configure-default-post':
    command => "/bin/bash -c 'post_ids=$(/usr/local/bin/wp post list --post_type=post --post_status=any --name=hello-world --field=ID --format=ids --path=${wp_path} --allow-root); if [ -z \"\$post_ids\" ]; then post_ids=$(/usr/local/bin/wp post list --post_type=post --post_status=any --name=instalacion-automatizada-wordpress-puppet --field=ID --format=ids --path=${wp_path} --allow-root); fi; if [ -n \"\$post_ids\" ]; then for post_id in \$post_ids; do /usr/local/bin/wp post update \"\$post_id\" --post_title=\"${wp_post_title}\" --post_content=\"${wp_post_content}\" --path=${wp_path} --allow-root; done; else /usr/local/bin/wp post create --post_type=post --post_status=publish --post_name=instalacion-automatizada-wordpress-puppet --post_title=\"${wp_post_title}\" --post_content=\"${wp_post_content}\" --path=${wp_path} --allow-root; fi'",
    unless  => "/bin/bash -c 'post_ids=$(/usr/local/bin/wp post list --post_type=post --post_status=any --name=hello-world --field=ID --format=ids --path=${wp_path} --allow-root); if [ -z \"\$post_ids\" ]; then post_ids=$(/usr/local/bin/wp post list --post_type=post --post_status=any --name=instalacion-automatizada-wordpress-puppet --field=ID --format=ids --path=${wp_path} --allow-root); fi; for post_id in \$post_ids; do current_title=$(/usr/local/bin/wp post get \"\$post_id\" --field=post_title --path=${wp_path} --allow-root); current_content=$(/usr/local/bin/wp post get \"\$post_id\" --field=post_content --path=${wp_path} --allow-root); if [ \"\$current_title\" = \"${wp_post_title}\" ] && [ \"\$current_content\" = \"${wp_post_content}\" ]; then exit 0; fi; done; exit 1'",
    provider => shell,
    timeout => 300,
    require => Exec['install-wordpress'],
  }

  # Eliminar la página predeterminada si todavía existe
  exec { 'delete-sample-page':
    command => "/bin/bash -c 'page_ids=$(/usr/local/bin/wp post list --post_type=page --post_status=any --name=sample-page --field=ID --format=ids --path=${wp_path} --allow-root); for page_id in \$page_ids; do /usr/local/bin/wp post delete \"\$page_id\" --force --path=${wp_path} --allow-root; done'",
    onlyif  => "/usr/local/bin/wp post list --post_type=page --post_status=any --name=sample-page --field=ID --format=ids --path=${wp_path} --allow-root | /usr/bin/grep -q .",
    provider => shell,
    require => Exec['install-wordpress'],
  }

  # Eliminar la pagina predeterminada de Apache
  file { "${wp_path}/index.html":
    ensure  => absent,
    require => Exec['install-wordpress'],
  }

  # Configurar permisos de WordPress
  exec { 'wordpress-ownership':
    command  => '/usr/bin/chown -R root:www-data /var/www/html',
    unless   => '/usr/bin/test -z "$(/usr/bin/find /var/www/html \( ! -user root -o ! -group www-data \) -print -quit)"',
    provider => shell,
    require  => Exec['install-wordpress'],
  }

  # Proteger el archivo de configuracion
  file { "${wp_path}/wp-config.php":
    ensure  => file,
    owner   => 'root',
    group   => 'www-data',
    mode    => '0640',
    require => Exec['wordpress-ownership'],
  }

}
