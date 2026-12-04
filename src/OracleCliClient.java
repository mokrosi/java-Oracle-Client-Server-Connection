import java.io.FileInputStream;
import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.Properties;
import java.util.Scanner;

public class OracleCliClient {

    public static void main(String[] commandLineArguments) {
        // Load database settings from config.properties
        Properties databaseProperties = new Properties();

        try {
            FileInputStream propertiesFileStream = new FileInputStream("config.properties");
            databaseProperties.load(propertiesFileStream);
            propertiesFileStream.close();
        } catch (IOException fileReadException) {
            System.out.println("Error: Could not read config.properties file.");
            System.out.println("Details: " + fileReadException.getMessage());
            return;
        }

        // Read connection values and build the Oracle Thin JDBC URL
        String databaseHost = databaseProperties.getProperty("database.host");
        String databasePort = databaseProperties.getProperty("database.port");
        String databaseSid = databaseProperties.getProperty("database.sid");
        String databaseUsername = databaseProperties.getProperty("database.username");
        String databasePassword = databaseProperties.getProperty("database.password");

        String connectionUrl = "jdbc:oracle:thin:@" + databaseHost + ":" + databasePort + ":" + databaseSid;

        Connection databaseConnection = null;
        Scanner userInputScanner = new Scanner(System.in);

        try {
            // Load the Oracle JDBC driver and open the connection
            Class.forName("oracle.jdbc.driver.OracleDriver");
            System.out.println("Connecting to Oracle Database at " + databaseHost + ":" + databasePort + " (SID: " + databaseSid + ")...");

            databaseConnection = DriverManager.getConnection(connectionUrl, databaseUsername, databasePassword);
            System.out.println("Connection Opened Successfully");
            System.out.println("Type your SQL statement below, or type 'exit' / 'quit' to close.");

            // Keep reading and running SQL commands until the user types exit or quit
            while (true) {
                System.out.print("enter SQL : ");

                if (!userInputScanner.hasNextLine()) {
                    break;
                }

                String userSqlInput = userInputScanner.nextLine().trim();

                if (userSqlInput.isEmpty()) {
                    continue;
                }

                if (userSqlInput.equalsIgnoreCase("exit") || userSqlInput.equalsIgnoreCase("quit")) {
                    break;
                }

                // Strip trailing ';' if typed, since Oracle JDBC rejects it
                if (userSqlInput.endsWith(";")) {
                    userSqlInput = userSqlInput.substring(0, userSqlInput.length() - 1).trim();
                }

                executeSqlStatement(databaseConnection, userSqlInput);
            }

        } catch (ClassNotFoundException driverNotFoundException) {
            System.out.println("Error: Oracle JDBC Driver not found.");
            System.out.println("Make sure ojdbc8.jar is inside the lib/ folder.");
        } catch (SQLException connectionException) {
            System.out.println("Error: Could not connect to the Oracle Database.");
            System.out.println("Details: " + connectionException.getMessage());
        } finally {
            // Always clean up scanner and close the DB connection before exiting
            userInputScanner.close();

            if (databaseConnection != null) {
                try {
                    databaseConnection.close();
                    System.out.println("Connection Closed Successfully.");
                } catch (SQLException closeException) {
                    System.out.println("Error while closing connection: " + closeException.getMessage());
                }
            }
        }
    }

    private static void executeSqlStatement(Connection databaseConnection, String sqlQuery) {
        try (Statement sqlStatement = databaseConnection.createStatement()) {
            // execute() returns true for SELECT queries and false for INSERT/UPDATE/DELETE/DDL
            boolean hasResultSet = sqlStatement.execute(sqlQuery);

            if (hasResultSet) {
                try (ResultSet queryResultSet = sqlStatement.getResultSet()) {
                    printResultSet(queryResultSet);
                }
            } else {
                int affectedRowCount = sqlStatement.getUpdateCount();
                if (affectedRowCount >= 0) {
                    System.out.println("Query executed successfully. Rows affected: " + affectedRowCount);
                } else {
                    System.out.println("Statement executed successfully.");
                }
            }
        } catch (SQLException queryException) {
            System.out.println("SQL Error: " + queryException.getMessage());
        }
    }

    private static void printResultSet(ResultSet queryResultSet) throws SQLException {
        // Use metadata to figure out how many columns came back and their names
        ResultSetMetaData resultMetaData = queryResultSet.getMetaData();
        int totalColumns = resultMetaData.getColumnCount();

        // Print column headers
        for (int columnIndex = 1; columnIndex <= totalColumns; columnIndex++) {
            String columnName = resultMetaData.getColumnName(columnIndex);
            System.out.print(columnName);
            if (columnIndex < totalColumns) {
                System.out.print(" | ");
            }
        }
        System.out.println();
        System.out.println("----------------------------------------");

        // Loop through each row and print its values
        int totalRows = 0;
        while (queryResultSet.next()) {
            for (int columnIndex = 1; columnIndex <= totalColumns; columnIndex++) {
                String columnValue = queryResultSet.getString(columnIndex);
                System.out.print(columnValue != null ? columnValue : "NULL");
                if (columnIndex < totalColumns) {
                    System.out.print(" | ");
                }
            }
            System.out.println();
            totalRows++;
        }

        System.out.println("(" + totalRows + " row(s) returned)");
    }
}
