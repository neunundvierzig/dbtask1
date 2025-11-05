DROP TABLE IF EXISTS ticket CASCADE;
DROP TABLE IF EXISTS movie_genre CASCADE;
DROP TABLE IF EXISTS showtime CASCADE;
DROP TABLE IF EXISTS seat CASCADE;
DROP TABLE IF EXISTS visitor CASCADE;
DROP TABLE IF EXISTS hall CASCADE;
DROP TABLE IF EXISTS genre CASCADE;
DROP TABLE IF EXISTS movie CASCADE;
DROP TABLE IF EXISTS theater CASCADE;

-- Table: theater
CREATE TABLE theater (
    theater_id SERIAL PRIMARY KEY,
    name VARCHAR(150) NOT NULL UNIQUE,
    city VARCHAR(100),
    address VARCHAR(255),
    phone VARCHAR(30)
);

-- Table: hall
CREATE TABLE hall (
    hall_id SERIAL PRIMARY KEY,
    theater_id INT NOT NULL,
    hall_number VARCHAR(20) NOT NULL,
    capacity INT NOT NULL CHECK (capacity > 0),
    screen_type VARCHAR(50),
    CONSTRAINT fk_hall_theater FOREIGN KEY (theater_id)
        REFERENCES theater (theater_id)
        ON DELETE CASCADE,
    CONSTRAINT uq_hall_per_theater UNIQUE (theater_id, hall_number)
);

-- Table: movie
CREATE TABLE movie (
    movie_id SERIAL PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    release_year INT CHECK (release_year >= 1888),
    duration_minutes INT NOT NULL CHECK (duration_minutes > 0),
    age_rating VARCHAR(10),
    description TEXT,
    language VARCHAR(50)
);

-- Table: genre
CREATE TABLE genre (
    genre_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);

-- Table: movie_genre 
CREATE TABLE movie_genre (
    movie_genre_id SERIAL PRIMARY KEY,
    movie_id INT NOT NULL,
    genre_id INT NOT NULL,
    CONSTRAINT fk_moviegenre_movie FOREIGN KEY (movie_id)
        REFERENCES movie (movie_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_moviegenre_genre FOREIGN KEY (genre_id)
        REFERENCES genre (genre_id)
        ON DELETE CASCADE,
    CONSTRAINT uq_movie_genre UNIQUE (movie_id, genre_id)
);

-- Table: showtime
CREATE TABLE showtime (
    showtime_id SERIAL PRIMARY KEY,
    movie_id INT NOT NULL,
    hall_id INT NOT NULL,
    start_time TIMESTAMP NOT NULL,
    end_time TIMESTAMP,
    base_ticket_price NUMERIC(8,2) NOT NULL DEFAULT 0 CHECK (base_ticket_price >= 0),
    FOREIGN KEY (movie_id) REFERENCES movie (movie_id) ON DELETE CASCADE,
    FOREIGN KEY (hall_id) REFERENCES hall (hall_id) ON DELETE CASCADE,
    CHECK (end_time IS NULL OR end_time > start_time)
);

-- Table: seat
CREATE TABLE seat (
    seat_id SERIAL PRIMARY KEY,
    hall_id INT NOT NULL,
    row_number VARCHAR(5) NOT NULL,
    seat_number INT NOT NULL CHECK (seat_number > 0),
    FOREIGN KEY (hall_id) REFERENCES hall (hall_id) ON DELETE CASCADE,
    CONSTRAINT uq_seat_per_hall UNIQUE (hall_id, row_number, seat_number)
);

-- Table: visitor
CREATE TABLE visitor (
    visitor_id SERIAL PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100),
    email VARCHAR(150) UNIQUE,
    phone VARCHAR(30),
    date_joined DATE NOT NULL DEFAULT CURRENT_DATE,
    referred_by INT,
    FOREIGN KEY (referred_by) REFERENCES visitor(visitor_id)
);

-- Table: ticket
CREATE TABLE ticket (
    ticket_id SERIAL PRIMARY KEY,
    showtime_id INT NOT NULL,
    visitor_id INT NOT NULL,
    seat_id INT NOT NULL,
    purchase_time TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    price_paid NUMERIC(8,2) NOT NULL CHECK (price_paid >= 0),
    FOREIGN KEY (showtime_id) REFERENCES showtime (showtime_id) ON DELETE CASCADE,
    FOREIGN KEY (visitor_id) REFERENCES visitor (visitor_id) ON DELETE CASCADE,
    FOREIGN KEY (seat_id) REFERENCES seat (seat_id) ON DELETE CASCADE,
    CONSTRAINT uq_ticket_unique_seat_per_show UNIQUE (showtime_id, seat_id)
);

CREATE INDEX IF NOT EXISTS idx_showtime_movie ON showtime(movie_id);
CREATE INDEX IF NOT EXISTS idx_ticket_showtime ON ticket(showtime_id);
CREATE INDEX IF NOT EXISTS idx_ticket_visitor ON ticket(visitor_id);
