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
    request.setCharacterEncoding("UTF-8");
    String message = "";
    MovieBean movie = null;
    Integer movieId = null;
    if ("POST".equals(request.getMethod())) {
        String token = request.getParameter("editToken");
        movieId = token == null ? null : (Integer) session.getAttribute("editMovie:" + token);
        try {
            if (movieId == null) {
                throw new IllegalArgumentException("This edit form has expired. Select the movie again.");
            }
            int year = Integer.parseInt(request.getParameter("year"));
            int runtime = Integer.parseInt(request.getParameter("runtime"));
            boolean updated = movieDatabase.updateMovie(movieId, request.getParameter("title"),
                    request.getParameter("director"), year, request.getParameter("genre"), runtime);
            if (!updated) {
                response.setStatus(404);
                message = "That movie no longer exists. No record was updated.";
            } else {
                session.removeAttribute("editMovie:" + token);
                // Redirect after a successful POST so refresh cannot repeat the update.
                session.setAttribute("updatedMovie:" + token, movieId);
                response.sendRedirect("updated.jsp?receipt=" + token);
                return;
            }
        } catch (NumberFormatException exception) {
            response.setStatus(400);
            message = "Release year and runtime must be whole numbers. Use Back to correct your entries.";
        } catch (IllegalArgumentException exception) {
            response.setStatus(400);
            message = exception.getMessage() + " Use Back to correct your entries.";
        } catch (SQLException exception) {
            application.log("Unable to update movie", exception);
            response.setStatus(503);
            message = "The database is unavailable. Please try again.";
        }
    } else if ("GET".equals(request.getMethod())) {
        String receipt = request.getParameter("receipt");
        movieId = receipt == null ? null : (Integer) session.getAttribute("updatedMovie:" + receipt);
        if (movieId == null) {
            response.setStatus(400);
            message = "Select a movie and submit the edit form first.";
        } else {
            try {
                movie = movieDatabase.findMovie(movieId);
                if (movie == null) {
                    response.setStatus(404);
                    message = "The updated movie is no longer available.";
                } else { message = "Changes saved successfully."; }
            } catch (SQLException exception) {
                application.log("Unable to display updated movie", exception);
                response.setStatus(503);
                message = "Changes were saved, but the record could not be loaded. Please refresh.";
            }
        }
    } else {
        response.setStatus(405);
        response.setHeader("Allow", "GET, POST");
        message = "Use the edit form to update a movie.";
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
    <div class="table-container">
        <table>
            <caption>Updated movie record</caption>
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
                <tr>
                    <td><%= movie.getMovieId() %></td>
                    <td><%= escapeText(movie.getTitle()) %></td>
                    <td><%= escapeText(movie.getDirector()) %></td>
                    <td><%= movie.getReleaseYear() %></td>
                    <td><%= escapeText(movie.getGenre()) %></td>
                    <td><%= movie.getRuntimeMinutes() %></td>
                </tr>
            </tbody>
        </table>
    </div>
<% } %>
    <p><a class="button" href="update.jsp">Update another movie</a></p>
</main>
</body>
</html>
