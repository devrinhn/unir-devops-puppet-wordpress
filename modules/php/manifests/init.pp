class php {

  $php_packages = [
    'php',
    'php-cli',
    'libapache2-mod-php',
    'php-mysql',
    'php-curl',
    'php-gd',
    'php-mbstring',
    'php-xml',
    'php-zip',
    'php-intl',
    'php-bcmath',
  ]

  package { $php_packages:
    ensure  => installed,
    require => Package['apache2'],
    notify  => Service['apache2'],
  }

}
