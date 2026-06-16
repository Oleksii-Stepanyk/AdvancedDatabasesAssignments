# Redis: Caching and Use Cases
## Caching

Redis stores data directly in RAM, which several times faster, than disk. Reading data from it is also much faster. Caching reduces database load by storing frequently accessed data in RAM (sort of how pages in PostgreSQL work). Redis tuned and optimized by itself, which increases speed and efficiency. 

## Use Cases

### 1. Caching

Main use case - caching of frequently accessed data. This speeds up data retrival, and reduces load on the primary database. With TTL we can automatically expire old data. Using LRU eviction algorithm we can automatically evict least recently used data.  

### 2. Rate Limiting

Allows to control access to specific API endpoint within some time window, which prevents bot attacks or overload. Redis has atomic increments for numeric values, which perfectly fits for this use-case.

### 3. Session Management

Storing current session info to remove need polling database for each request. This also creates independence if the webserver scales or instance drops.

### 4. Real Time Leaderboard

Sorted Sets (from Bonus task) allows us to create dynamic leaderboards, that are updated frequently. 

### 5. Distributed Locks

Prevent race condition between microservices, when they try to access the same resource.