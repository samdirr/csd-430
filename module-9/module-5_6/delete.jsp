<%-- Sam Dirr | CSD430 | Assignment 9.2 | December 13, 2026
Project Part 4: Delete selected movies and display all remaining records.
Source assistance: OpenAI ChatGPT (https://chatgpt.com/).
--%>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List,java.util.ArrayList,java.util.UUID,java.sql.SQLException,movies.MovieBean" %>
<jsp:useBean id="movieDatabase" class="movies.MovieDatabaseBean" scope="page" />
<%!
    // Encode database text before placing it in HTML.
    private String escapeText(String value) {
        if (value == null) { return ""; }
        return value.replace("&", "&amp;").replace("<", "&lt;")
                .replace(">", "&gt;").replace("\"", "&quot;").replace("'", "&#39;");
    }
%>
<%
    request.setCharacterEncoding("UTF-8");
    response.setHeader("Cache-Control", "no-store");
    String message = "";
    String token = (String) session.getAttribute("deleteToken");
    if (token == null) {
        token = UUID.randomUUID().toString();
        session.setAttribute("deleteToken", token);
    }
    if ("POST".equals(request.getMethod())) {
        try {
            if (!token.equals(request.getParameter("deleteToken"))) {
                throw new IllegalArgumentException("This form has expired. Please select a movie again.");
            }
            int movieId = Integer.parseInt(request.getParameter("movieId"));
            boolean deleted = movieDatabase.deleteMovie(movieId);
            session.setAttribute("deleteMessage", deleted
                    ? "Movie ID " + movieId + " was deleted."
                    : "That movie no longer exists. No record was deleted.");
            session.removeAttribute("deleteToken");
            // Refreshing the return page must not repeat a deletion.
            response.sendRedirect("delete.jsp");
            return;
        } catch (NumberFormatException exception) {
            response.setStatus(400);
            message = "Select a valid whole-number movie ID.";
        } catch (IllegalArgumentException exception) {
            response.setStatus(400);
            message = exception.getMessage();
        } catch (SQLException exception) {
            application.log("Unable to delete movie", exception);
            response.setStatus(503);
            message = "The deletion could not be completed. Please try again.";
        }
    } else if ("GET".equals(request.getMethod())) {
        String result = (String) session.getAttribute("deleteMessage");
        if (result != null) {
            message = result;
            session.removeAttribute("deleteMessage");
        }
    } else {
        response.setStatus(405);
        response.setHeader("Allow", "GET, POST");
        message = "Use the form to delete a movie.";
    }
    // A single refreshed list keeps table rows and dropdown keys consistent.
    List<MovieBean> movies = new ArrayList<>();
    boolean loaded = false;
    try {
        movies = movieDatabase.getAllMovies();
        loaded = true;
    } catch (SQLException exception) {
        application.log("Unable to load remaining movies", exception);
        response.setStatus(503);
        message += " The movie list is unavailable. Please refresh to try again.";
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Delete a Movie | Sam Dirr</title>
    <link rel="stylesheet" href="styles.css">
</head>
<body>
<main>
    <p><a href="index.jsp">Project home</a></p>
    <h1>Delete a Movie</h1>
    <p>Sam Dirr | CSD430 | Assignment 9.2 | Project Part 4</p>
    <p>This collection lists movies by their unique ID, title, director, release year,
       genre, and runtime in minutes. Select a movie ID to permanently delete its record.</p>
<% if (!message.isEmpty()) { %>
    <p class="notice" role="status"><%= escapeText(message) %></p>
<% } %>
    <div class="table-container">
        <table>
            <caption>Movie collection — all remaining records</caption>
            <thead>
                <tr>
                    <th scope="col">Movie ID<br>INT (primary key)</th>
                    <th scope="col">Title<br>VARCHAR(150)</th>
                    <th scope="col">Director<br>VARCHAR(100)</th>
                    <th scope="col">Release year<br>SMALLINT UNSIGNED</th>
                    <th scope="col">Genre<br>VARCHAR(50)</th>
                    <th scope="col">Runtime (minutes)<br>SMALLINT UNSIGNED</th>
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
            </tbody>
        </table>
    </div>
<% if (loaded && movies.isEmpty()) { %>
    <p>No movies remain in the collection.</p>
<% } %>
    <form action="delete.jsp" method="post">
        <input type="hidden" name="deleteToken" value="<%= escapeText(token) %>">
        <fieldset <%= !loaded || movies.isEmpty() ? "disabled" : "" %>>
            <legend>Delete one movie</legend>
            <label for="movieId">Movie ID (primary key)</label>
            <select id="movieId" name="movieId" required>
                <option value="">Select a movie ID</option>
<% for (MovieBean movie : movies) { %>
                <option value="<%= movie.getMovieId() %>"><%= movie.getMovieId() %></option>
<% } %>
            </select>
            <button type="submit">Delete Movie</button>
        </fieldset>
    </form>
</main>
</body>
</html>
