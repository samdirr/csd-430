<%-- Sam Dirr | CSD430 | Assignment 8.2 | December 5, 2026
Project Part 3: Update an existing movie using the original database and JavaBeans.
Source assistance: OpenAI ChatGPT (https://chatgpt.com/).
--%>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List,java.util.ArrayList,java.sql.SQLException,movies.MovieBean" %>
<jsp:useBean id="movieDatabase" class="movies.MovieDatabaseBean" scope="page" />
<%!
    // Escape both text and attribute values before displaying database/user input.
    private String escapeText(String value) {
        if (value == null) { return ""; }
        return value.replace("&", "&amp;").replace("<", "&lt;")
                .replace(">", "&gt;").replace("\"", "&quot;").replace("'", "&#39;");
    }
%>
<%
    MovieBean movie = null;
    String message = "";
    String editToken = "";
    try {
        int movieId = Integer.parseInt(request.getParameter("movieId"));
        if (movieId < 1) { throw new NumberFormatException(); }
        movie = movieDatabase.findMovie(movieId);
        if (movie == null) {
            response.setStatus(404);
            message = "That movie no longer exists. Please select another movie.";
        } else {
            // Keep the selected key on the server, associated with this edit form.
            editToken = java.util.UUID.randomUUID().toString();
            session.setAttribute("editMovie:" + editToken, movieId);
        }
    } catch (NumberFormatException exception) {
        response.setStatus(400);
        message = "Please select a valid movie ID.";
    } catch (SQLException exception) {
        application.log("Unable to load movie for editing", exception);
        response.setStatus(503);
        message = "The database is unavailable. Please try again.";
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Update a Movie | Sam Dirr</title>
    <link rel="stylesheet" href="styles.css">
</head>
<body>
<main>
    <p><a href="index.jsp">Project home</a></p>
    <h1>Update a Movie</h1>
    <p>Sam Dirr | CSD430 | Assignment 8.2 | Project Part 3</p>
<% if (!message.isEmpty()) { %>
    <p class="notice" role="alert"><%= escapeText(message) %></p>
<% } %>
<% if (movie != null) { %>
    <p>Movie ID: <strong><%= movie.getMovieId() %></strong> (cannot be changed)</p>
    <form class="movie-form" method="post" action="updated.jsp">
        <input type="hidden" name="editToken" value="<%= editToken %>">
        <div class="field">
            <label for="title">Title</label>
            <input id="title" name="title" type="text" maxlength="150" required value="<%= escapeText(movie.getTitle()) %>">
        </div>
        <div class="field">
            <label for="director">Director</label>
            <input id="director" name="director" type="text" maxlength="100" required value="<%= escapeText(movie.getDirector()) %>">
        </div>
        <div class="field">
            <label for="year">Release year</label>
            <input id="year" name="year" type="number" min="1888" max="<%= java.time.Year.now().getValue() + 5 %>" required value="<%= movie.getReleaseYear() %>">
        </div>
        <div class="field">
            <label for="genre">Genre</label>
            <input id="genre" name="genre" type="text" maxlength="50" required value="<%= escapeText(movie.getGenre()) %>">
        </div>
        <div class="field">
            <label for="runtime">Runtime (minutes)</label>
            <input id="runtime" name="runtime" type="number" min="1" max="65535" required value="<%= movie.getRuntimeMinutes() %>">
        </div>
        <button type="submit">Save Changes</button>
    </form>
<% } %>
    <p><a href="update.jsp">Choose another movie</a></p>
</main>
</body>
</html>
