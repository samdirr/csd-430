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
    List<Integer> movieIds = new ArrayList<>();
    String message = "";
    try {
        movieIds = movieDatabase.getMovieIds();
        if (movieIds.isEmpty()) { message = "No movies are available to update."; }
    } catch (SQLException exception) {
        application.log("Unable to list movie IDs", exception);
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
    <p>Select the ID of the movie you want to edit.</p>
<% if (!movieIds.isEmpty()) { %>
    <form method="get" action="edit.jsp">
        <label for="movieId">Movie ID</label>
        <select id="movieId" name="movieId" required>
            <option value="" disabled selected>Choose a movie ID</option>
<% for (Integer movieId : movieIds) { %>
            <option value="<%= movieId %>"><%= movieId %></option>
<% } %>
        </select>
        <button type="submit">Edit Movie</button>
    </form>
<% } %>
</main>
</body>
</html>
