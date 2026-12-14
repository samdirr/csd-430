<%--
Sam Dirr | CSD430 | Assignment 7.2 | November 28, 2026
Purpose: Add a movie to the existing database and display every record.
Source: Created with assistance from OpenAI ChatGPT (https://chatgpt.com/).
Java control flow uses scriptlets; HTML tags remain outside scriptlets.
--%>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List,java.util.ArrayList,java.sql.SQLException,movies.MovieBean" %>
<jsp:useBean id="movieDatabase" class="movies.MovieDatabaseBean" scope="page" />
<%!
    private String escapeText(String value) {
        if (value == null) { return ""; }
        return value.replace("&", "&amp;").replace("<", "&lt;")
                .replace(">", "&gt;").replace("\"", "&quot;").replace("'", "&#39;");
    }
%>
<%
    request.setCharacterEncoding("UTF-8");
    String title = "", director = "", year = "", genre = "", runtime = "";
    String message = "";
    List<MovieBean> movies = new ArrayList<>();
    boolean databaseAvailable = true;
    int maximumYear = java.time.Year.now().getValue() + 5;
    // A per-session token prevents other sites from submitting this form.
    String token;
    synchronized (session) {
        token = (String) session.getAttribute("movieCreateToken");
        if (token == null) {
            token = java.util.UUID.randomUUID().toString();
            session.setAttribute("movieCreateToken", token);
        }
        if ("GET".equals(request.getMethod())) {
            String saved = (String) session.getAttribute("movieCreateNotice");
            if (saved != null) {
                message = saved;
                session.removeAttribute("movieCreateNotice");
            }
        }
    }
    if ("POST".equals(request.getMethod())) {
        title = request.getParameter("title");
        director = request.getParameter("director");
        year = request.getParameter("releaseYear");
        genre = request.getParameter("genre");
        runtime = request.getParameter("runtimeMinutes");
        if (!token.equals(request.getParameter("token"))) {
            response.setStatus(403);
            message = "The form expired. Please try again using this form.";
        } else {
            try {
                int releaseYear = Integer.parseInt(year == null ? "" : year.trim());
                int runtimeMinutes = Integer.parseInt(runtime == null ? "" : runtime.trim());
                int movieId = movieDatabase.addMovie(title, director, releaseYear, genre, runtimeMinutes);
                session.setAttribute("movieCreateNotice", "Movie added successfully with ID " + movieId + ".");
                // Redirect after saving so refreshing the results does not insert again.
                response.sendRedirect("create.jsp");
                return;
            } catch (NumberFormatException exception) {
                response.setStatus(400);
                message = "Release year and runtime must be whole numbers.";
            } catch (IllegalArgumentException exception) {
                response.setStatus(400);
                message = exception.getMessage();
            } catch (SQLException exception) {
                application.log("Unable to create a movie", exception);
                response.setStatus(503);
                message = "Unable to save the movie. Please check the database connection.";
            }
        }
    }
    try {
        movies = movieDatabase.getAllMovies();
    } catch (SQLException exception) {
        application.log("Unable to list movies", exception);
        response.setStatus(503);
        databaseAvailable = false;
        message += " The movie list is unavailable. Please check the database connection.";
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Add a Movie | Sam Dirr CSD430</title>
    <link rel="stylesheet" href="styles.css">
</head>
<body>
<main>
    <p><a href="index.jsp">Project home</a> | <a href="read.jsp">Find a Movie</a></p>
    <h1>Add a Movie</h1>
    <p>Sam Dirr | CSD430 | Assignment 7.2 | Project Part 2</p>
    <p>Add to the movie collection using the five required fields below. A unique
       movie ID is assigned when the record is saved. All records appear below.</p>
<% if (!message.isEmpty()) { %>
    <p class="notice" role="status"><%= escapeText(message) %></p>
<% } %>
    <form class="movie-form" method="post" action="create.jsp">
        <input type="hidden" name="token" value="<%= escapeText(token) %>">
        <div class="field">
            <label for="title">Title</label>
            <input id="title" name="title" maxlength="150" value="<%= escapeText(title) %>" required>
        </div>
        <div class="field">
            <label for="director">Director</label>
            <input id="director" name="director" maxlength="100" value="<%= escapeText(director) %>" required>
        </div>
        <div class="field">
            <label for="releaseYear">Release year (1888–<%= maximumYear %>)</label>
            <input id="releaseYear" name="releaseYear" type="number" min="1888" max="<%= maximumYear %>" value="<%= escapeText(year) %>" required>
        </div>
        <div class="field">
            <label for="genre">Genre</label>
            <input id="genre" name="genre" maxlength="50" value="<%= escapeText(genre) %>" required>
        </div>
        <div class="field">
            <label for="runtimeMinutes">Runtime in minutes (1–65535)</label>
            <input id="runtimeMinutes" name="runtimeMinutes" type="number" min="1" max="65535" value="<%= escapeText(runtime) %>" required>
        </div>
        <button type="submit">Add Movie</button>
    </form>
    <h2>All Movies</h2>
<% if (databaseAvailable) { %>
    <div class="table-container">
        <table>
            <caption>Complete movie collection: <%= movies.size() %> records</caption>
            <thead>
                <tr>
                    <th scope="col">Movie ID</th><th scope="col">Title</th>
                    <th scope="col">Director</th><th scope="col">Release Year</th>
                    <th scope="col">Genre</th><th scope="col">Runtime (minutes)</th>
                </tr>
            </thead>
            <tbody>
<% for (MovieBean movie : movies) { %>
                <tr>
                    <td><%= movie.getMovieId() %></td>
                    <td><%= escapeText(movie.getTitle()) %></td>
                    <td><%= escapeText(movie.getDirector()) %></td>
                    <td><%= movie.getReleaseYear() %></td>
                    <td><%= escapeText(movie.getGenre()) %></td>
                    <td><%= movie.getRuntimeMinutes() %></td>
                </tr>
<% } %>
<% if (movies.isEmpty()) { %>
                <tr><td colspan="6">No movies yet. Add the first movie above.</td></tr>
<% } %>
            </tbody>
        </table>
    </div>
<% } %>
    <h2>Field Descriptions</h2>
    <dl>
        <dt>Movie ID</dt><dd>The unique primary key assigned on submission.</dd>
        <dt>Title</dt><dd>The movie name, up to 150 characters.</dd>
        <dt>Director</dt><dd>The director's name, up to 100 characters.</dd>
        <dt>Release Year</dt><dd>The release year, from 1888 through five years from now.</dd>
        <dt>Genre</dt><dd>The movie category, up to 50 characters.</dd>
        <dt>Runtime</dt><dd>The running time in whole minutes.</dd>
    </dl>
</main>
</body>
</html>
