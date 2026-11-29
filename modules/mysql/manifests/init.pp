class mysql {

  package { 'mysql-server':
    ensure => installed,
  }

  service { 'mysql':
    ensure  => running,
    enable  => true,
    require => Package['mysql-server'],
  }

  exec { 'create-wordpress-database':
    command  => "/usr/bin/mysql -e \"CREATE DATABASE IF NOT EXISTS wordpress CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;\"",
    unless   => "/usr/bin/mysql -Nse \"SELECT SCHEMA_NAME FROM INFORMATION_SCHEMA.SCHEMATA WHERE SCHEMA_NAME = 'wordpress';\" | /usr/bin/grep -qx wordpress",
    provider => shell,
    require  => Service['mysql'],
  }

  exec { 'create-wordpress-user':
    command  => "/usr/bin/mysql -e \"CREATE USER IF NOT EXISTS 'wordpress_user'@'localhost' IDENTIFIED BY 'WordPressLab2026!';\"",
    unless   => "/usr/bin/mysql -Nse \"SELECT User FROM mysql.user WHERE User = 'wordpress_user' AND Host = 'localhost';\" | /usr/bin/grep -qx wordpress_user",
    provider => shell,
    require  => Service['mysql'],
  }

  exec { 'grant-wordpress-privileges':
    command  => "/usr/bin/mysql -e \"GRANT ALL PRIVILEGES ON wordpress.* TO 'wordpress_user'@'localhost';\"",
    unless   => "/usr/bin/mysql -Nse \"SHOW GRANTS FOR 'wordpress_user'@'localhost';\" | /usr/bin/grep -F 'GRANT ALL PRIVILEGES ON `wordpress`.*'",
    provider => shell,
    require  => [
      Exec['create-wordpress-database'],
      Exec['create-wordpress-user'],
    ],
  }

}
