/*
 * Sam Dirr | CSD430 | Modules 5.3 and 6.3 | November 22, 2026
 * Source: Generated with assistance from OpenAI ChatGPT (https://chatgpt.com/).
 * Course context: Bellevue University Modules 5 and 6 CRUD examples.
 */
package movies;

import java.io.Serializable;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/** Provides movie CRUD operations through JDBC. Module 9.2: December 13, 2026. */
public class MovieDatabaseBean implements Serializable {
    private static final long serialVersionUID = 1L;
    // Course credentials for a local MySQL instance only.
    private static final String URL = "jdbc:mysql://localhost:3306/CSD430"
            + "?sslMode=DISABLED&allowPublicKeyRetrieval=true&serverTimezone=UTC";

    public MovieDatabaseBean() { }

    public Connection openConnection() throws SQLException {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException exception) {
            throw new SQLException("MySQL Connector/J is missing from WEB-INF/lib.", exception);
        }
        return DriverManager.getConnection(URL, "student1", "pass");
    }

    /** Returns every key in numeric order for the JSP dropdown menu. */
    public List<Integer> getMovieIds() throws SQLException {
        List<Integer> movieIds = new ArrayList<>();
        String sql = "SELECT movie_id FROM sammoviesdata ORDER BY movie_id";
        try (Connection connection = openConnection();
             PreparedStatement statement = connection.prepareStatement(sql);
             ResultSet results = statement.executeQuery()) {
            while (results.next()) {
                movieIds.add(results.getInt("movie_id"));
            }
        }
        return movieIds;
    }

    /** Uses a parameterized query and closes all JDBC resources on every request. */
    public MovieBean findMovie(int movieId) throws SQLException {
        String sql = "SELECT movie_id, title, director, release_year, genre, "
                + "runtime_minutes FROM sammoviesdata WHERE movie_id = ?";
        try (Connection connection = openConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, movieId);
            try (ResultSet results = statement.executeQuery()) {
                if (!results.next()) {
                    return null;
                }
                MovieBean movie = new MovieBean();
                movie.setMovieId(results.getInt("movie_id"));
                movie.setTitle(results.getString("title"));
                movie.setDirector(results.getString("director"));
                movie.setReleaseYear(results.getInt("release_year"));
                movie.setGenre(results.getString("genre"));
                movie.setRuntimeMinutes(results.getInt("runtime_minutes"));
                return movie;
            }
        }
    }
    /** Module 7.2: Return all six fields of every movie for the results table. */
    public List<MovieBean> getAllMovies() throws SQLException {
        List<MovieBean> movies = new ArrayList<>();
        String sql = "SELECT movie_id, title, director, release_year, genre, "
                + "runtime_minutes FROM sammoviesdata ORDER BY movie_id";
        try (Connection connection = openConnection();
             PreparedStatement statement = connection.prepareStatement(sql);
             ResultSet results = statement.executeQuery()) {
            while (results.next()) {
                MovieBean movie = new MovieBean();
                movie.setMovieId(results.getInt("movie_id"));
                movie.setTitle(results.getString("title"));
                movie.setDirector(results.getString("director"));
                movie.setReleaseYear(results.getInt("release_year"));
                movie.setGenre(results.getString("genre"));
                movie.setRuntimeMinutes(results.getInt("runtime_minutes"));
                movies.add(movie);
            }
        }
        return movies;
    }

    /** Module 7.2: Validate input and assign the key only when inserting a movie.
     * Existing coursework uses explicit IDs, so no table migration is required.
     * The primary key prevents collisions; retry if another request takes our ID.
     */
    public int addMovie(String title, String director, int year, String genre,
                        int runtime) throws SQLException {
        title = requiredText(title, 150, "Title");
        director = requiredText(director, 100, "Director");
        genre = requiredText(genre, 50, "Genre");
        if (year < 1888 || year > java.time.Year.now().getValue() + 5) {
            throw new IllegalArgumentException("Enter a release year from 1888 through "
                    + (java.time.Year.now().getValue() + 5) + ".");
        }
        if (runtime < 1 || runtime > 65535) {
            throw new IllegalArgumentException("Runtime must be between 1 and 65535 minutes.");
        }
        String sql = "INSERT INTO sammoviesdata "
                + "(movie_id, title, director, release_year, genre, runtime_minutes) "
                + "VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection connection = openConnection()) {
            for (int attempt = 0; attempt < 5; attempt++) {
                long nextId;
                try (PreparedStatement next = connection.prepareStatement(
                        "SELECT COALESCE(MAX(movie_id), 0) + 1 FROM sammoviesdata");
                     ResultSet result = next.executeQuery()) {
                    result.next();
                    nextId = result.getLong(1);
                }
                if (nextId > Integer.MAX_VALUE) {
                    throw new SQLException("No more movie IDs are available.");
                }
                try (PreparedStatement statement = connection.prepareStatement(sql)) {
                    statement.setInt(1, (int) nextId);
                    statement.setString(2, title);
                    statement.setString(3, director);
                    statement.setInt(4, year);
                    statement.setString(5, genre);
                    statement.setInt(6, runtime);
                    statement.executeUpdate();
                    return (int) nextId;
                } catch (SQLException exception) {
                    // MySQL error 1062 means another insert already used this key.
                    if (exception.getErrorCode() != 1062 || attempt == 4) {
                        throw exception;
                    }
                }
            }
        }
        throw new SQLException("Unable to allocate a movie ID.");
    }

    /** Module 8.2: Update only the five editable fields; the primary key stays fixed. */
    public boolean updateMovie(int movieId, String title, String director, int year,
                               String genre, int runtime) throws SQLException {
        if (movieId < 1) {
            throw new IllegalArgumentException("Select a valid movie ID.");
        }
        title = requiredText(title, 150, "Title");
        director = requiredText(director, 100, "Director");
        genre = requiredText(genre, 50, "Genre");
        if (year < 1888 || year > java.time.Year.now().getValue() + 5) {
            throw new IllegalArgumentException("Enter a release year from 1888 through "
                    + (java.time.Year.now().getValue() + 5) + ".");
        }
        if (runtime < 1 || runtime > 65535) {
            throw new IllegalArgumentException("Runtime must be between 1 and 65535 minutes.");
        }
        String sql = "UPDATE sammoviesdata SET title = ?, director = ?, "
                + "release_year = ?, genre = ?, runtime_minutes = ? WHERE movie_id = ?";
        try (Connection connection = openConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, title);
            statement.setString(2, director);
            statement.setInt(3, year);
            statement.setString(4, genre);
            statement.setInt(5, runtime);
            statement.setInt(6, movieId);
            return statement.executeUpdate() == 1;
        }
    }

    /** Module 9.2: Delete only the selected primary key; report stale selections. */
    public boolean deleteMovie(int movieId) throws SQLException {
        if (movieId < 1) {
            throw new IllegalArgumentException("Select a valid movie ID.");
        }
        try (Connection connection = openConnection();
             PreparedStatement statement = connection.prepareStatement(
                     "DELETE FROM sammoviesdata WHERE movie_id = ?")) {
            statement.setInt(1, movieId);
            return statement.executeUpdate() == 1;
        }
    }

    private String requiredText(String value, int maximum, String field) {
        if (value == null || value.trim().isEmpty() || value.trim().length() > maximum) {
            throw new IllegalArgumentException(field + " is required (maximum "
                    + maximum + " characters).");
        }
        return value.trim();
    }
}
