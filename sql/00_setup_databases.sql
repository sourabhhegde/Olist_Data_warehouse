-- 1. Raw Layer
CREATE DATABASE IF NOT EXISTS olist_bronze
    DEFAULT CHARACTER SET utf8mb4
    DEFAULT COLLATE utf8mb4_unicode_ci;

-- 2. Cleansed Layer
CREATE DATABASE IF NOT EXISTS olist_silver
    DEFAULT CHARACTER SET utf8mb4
    DEFAULT COLLATE utf8mb4_unicode_ci;

-- 3. Business Layer
CREATE DATABASE IF NOT EXISTS olist_gold
    DEFAULT CHARACTER SET utf8mb4
    DEFAULT COLLATE utf8mb4_unicode_ci;