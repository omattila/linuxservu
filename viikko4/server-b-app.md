# Server B Flask Changes

Server B uses a separate Flask configuration because its MariaDB
database is configured in read-only mode.

## Homepage

The homepage reads the visitor counter using SELECT.
It does not increment the counter.

## Week 2

The Week 2 route reads the replicated visitor counter.
It does not execute UPDATE statements.

## Week 4

The Week 4 route displays the replicated visitor counter
from the local MariaDB replica.

## Database credentials

The application uses the viikko4_read database account.
The password is loaded from the WEEK4_DB_PASSWORD
environment variable.

The database account has SELECT permission only.
