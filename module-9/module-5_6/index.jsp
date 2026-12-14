<%--
Sam Dirr | CSD430 | Modules 5.2, 6.2, 5.3, and 6.3 | November 22, 2026
Purpose: Link to the module movie READ application and database deliverables.
Source: Generated with assistance from OpenAI ChatGPT (https://chatgpt.com/).
--%>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Movie Database | Sam Dirr CSD430</title>
    <link rel="stylesheet" href="styles.css">
</head>
<body>
<main>
    <h1>Movie Database</h1>
    <p>Sam Dirr | CSD430 | Modules 5, 6, 7, 8, and 9 | Project Part 4</p>
    <p>Explore a movie collection using its unique record IDs. Each record contains
       a title, director, release year, genre, and runtime.</p>
    <h2>DELETE Application — Assignment 9.2</h2>
    <p><a class="button" href="delete.jsp">Delete a Movie / View All Movies</a></p>
    <h2>UPDATE Application — Assignment 8.2</h2>
    <p><a class="button" href="update.jsp">Update a Movie</a></p>
    <h2>CREATE Application — Assignment 7.2</h2>
    <p><a class="button" href="create.jsp">Add a Movie / View All Movies</a></p>
    <h2>READ Application</h2>
    <p><a class="button" href="read.jsp">Find a Movie</a></p>
    <h2>Database Deliverables</h2>
    <ul>
        <li><a href="sql/samcreateTable.sql">Create the database and table</a></li>
        <li><a href="sql/sampopulateTable.sql">Populate the movie table</a></li>
        <li><a href="sql/samdropTable.sql">Drop the movie table</a></li>
    </ul>
    <p>SQL links open files for review. Execute them separately in a MySQL client.</p>
</main>
</body>
</html>
