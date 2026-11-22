
# Linux Server Project

## Project Overview

This project contains a Linux server environment running Ubuntu, Nginx, Flask and MariaDB.

The Week 4 assignment extends the original server by adding a second server, database replication and automated website backups.

## Servers

### Server A - Primary Server

- Public IP: 195.148.22.104
- Private IP: 192.168.1.238
- Hostname: project
- Role: Primary web server and MariaDB master

### Server B - Replica Server

- Public IP: 128.214.255.62
- Private IP: 192.168.1.203
- Hostname: server-b-week4
- Role: Replica web server and MariaDB replica

Server B was created using a snapshot of Server A.

## Website Pages

### Server A

- [Week 2 - Visitor Counter](http://195.148.22.104/viikko2/)

### Server B

- [Homepage](http://128.214.255.62/)
- [Week 2](http://128.214.255.62/viikko2/)
- [Week 3 - Server Report](http://128.214.255.62/viikko3/)
- [Week 4 - Database Replica](http://128.214.255.62/viikko4/)

## MariaDB Replication

MariaDB replication was configured from Server A to Server B.

- Server A acts as the primary database server.
- Server B acts as the replica.
- Database: viikko2
- Table: laskuri
- Replication uses binary logs.
- Server B has read-only mode enabled.
- A separate database account is used for read-only access.

The visitor counter is incremented on Server A. The updated value is replicated to Server B.

Server B displays the replicated counter without modifying the database.

## Automated Website Backups

An automated backup script is located at:

`viikko4/backup.sh`

The script:

1. Creates a compressed archive of `/var/www/html` on Server A.
2. Transfers the archive to Server B using SSH.
3. Stores backups in `/var/backups/week4/website`.
4. Keeps the two latest backup files.
5. Writes backup results to a log file.

### Backup Schedule

The backup runs every hour using cron:

`0 * * * * /bin/bash /home/ubuntu/week4/backup.sh`

The cron configuration is documented in:

`viikko4/crontab.txt`

## Backup Storage and Permissions

Backup files are stored outside the public web directory on Server B.

Storage location:

`/var/backups/week4/website`

The backup directory is owned by the ubuntu user and has restricted directory permissions.

## Testing and Results

The following tests were completed:

- Website backup script executed successfully.
- Two backup archives were created and retained.
- Backup log showed successful completion.
- A backup archive was extracted to a separate restore-test directory.
- Restored website files were checked.
- MariaDB replication was verified.
- Server B read-only mode was verified.
- Server B website was tested after reboot.
- MariaDB replication continued after reboot.
- Server A visitor counter updates appeared on Server B.

Replication status after reboot:

- Slave_IO_Running: Yes
- Slave_SQL_Running: Yes
- Seconds_Behind_Master: 0

## Security

- Server B MariaDB is configured with read-only mode.
- A separate read-only database account is used by the Flask application.
- Database credentials are stored outside the Git repository.
- SSH keys are not included in the repository.
- Backup files and database dumps are not committed to GitHub.

## Repository

GitHub:

https://github.com/omattila/linuxservu

