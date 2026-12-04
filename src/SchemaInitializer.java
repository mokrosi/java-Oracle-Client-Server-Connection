import java.io.BufferedReader;
import java.io.FileInputStream;
import java.io.FileReader;
import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.Properties;

public class SchemaInitializer {

    public static void main(String[] commandLineArguments) {
        Properties databaseProperties = new Properties();

        try (FileInputStream propertiesFileStream = new FileInputStream("config.properties")) {
            databaseProperties.load(propertiesFileStream);
        } catch (IOException fileReadException) {
            System.out.println("Error: Could not read config.properties file.");
            System.out.println("Details: " + fileReadException.getMessage());
            return;
        }

        String databaseHost = databaseProperties.getProperty("database.host");
        String databasePort = databaseProperties.getProperty("database.port");
        String databaseSid = databaseProperties.getProperty("database.sid");
        String databaseUsername = databaseProperties.getProperty("database.username");
        String databasePassword = databaseProperties.getProperty("database.password");

        String connectionUrl = "jdbc:oracle:thin:@" + databaseHost + ":" + databasePort + ":" + databaseSid;
        String schemaFilePath = "SQL/schema.sql";

        try {
            Class.forName("oracle.jdbc.driver.OracleDriver");
        } catch (ClassNotFoundException driverNotFoundException) {
            System.out.println("Error: Oracle JDBC Driver not found in lib/.");
            return;
        }

        try (Connection databaseConnection = DriverManager.getConnection(connectionUrl, databaseUsername, databasePassword)) {
            System.out.println("Connected to Oracle Database at " + databaseHost + ":" + databasePort + " (SID: " + databaseSid + ").");
            createSchemaIfMissing(databaseConnection, schemaFilePath);
            System.out.println("Schema setup finished.");
        } catch (SQLException connectionException) {
            System.out.println("Error: Could not connect to the Oracle Database.");
            System.out.println("Details: " + connectionException.getMessage());
        }
    }

    private static void createSchemaIfMissing(Connection databaseConnection, String schemaFilePath) {
        StringBuilder currentStatementBuilder = new StringBuilder();

        try (BufferedReader sqlFileReader = new BufferedReader(new FileReader(schemaFilePath))) {
            String currentLine;

            while ((currentLine = sqlFileReader.readLine()) != null) {
                String trimmedLine = currentLine.trim();

                if (trimmedLine.isEmpty() || trimmedLine.startsWith("--")) {
                    continue;
                }

                currentStatementBuilder.append(currentLine).append(" ");

                if (trimmedLine.endsWith(";")) {
                    String fullSqlStatement = currentStatementBuilder.toString().trim();
                    fullSqlStatement = fullSqlStatement.substring(0, fullSqlStatement.length() - 1).trim();
                    currentStatementBuilder.setLength(0);

                    executeCreateTableIfNotExists(databaseConnection, fullSqlStatement);
                }
            }
        } catch (IOException fileReadException) {
            System.out.println("Error: Could not read " + schemaFilePath);
            System.out.println("Details: " + fileReadException.getMessage());
        }
    }

    private static void executeCreateTableIfNotExists(Connection databaseConnection, String sqlStatement) {
        String tableName = extractTableName(sqlStatement);

        if (tableName != null && doesTableExist(databaseConnection, tableName)) {
            System.out.println("[SKIP] Table already exists: " + tableName);
            return;
        }

        try (Statement sqlStatementExecutor = databaseConnection.createStatement()) {
            sqlStatementExecutor.execute(sqlStatement);
            System.out.println("[OK] Created table: " + (tableName != null ? tableName : "statement"));
        } catch (SQLException sqlException) {
            System.out.println("[ERROR] Failed to create " + (tableName != null ? tableName : "statement") + ": " + sqlException.getMessage());
        }
    }

    private static String extractTableName(String sqlStatement) {
        String[] words = sqlStatement.trim().split("\\s+");
        if (words.length >= 3 && words[0].equalsIgnoreCase("CREATE") && words[1].equalsIgnoreCase("TABLE")) {
            return words[2].replace("(", "").trim();
        }
        return null;
    }

    private static boolean doesTableExist(Connection databaseConnection, String tableName) {
        String checkTableQuery = "SELECT COUNT(*) FROM user_tables WHERE table_name = ?";

        try (PreparedStatement checkStatement = databaseConnection.prepareStatement(checkTableQuery)) {
            checkStatement.setString(1, tableName.toUpperCase());
            try (ResultSet resultSet = checkStatement.executeQuery()) {
                if (resultSet.next()) {
                    return resultSet.getInt(1) > 0;
                }
            }
        } catch (SQLException sqlException) {
            System.out.println("[WARN] Could not check if table exists (" + tableName + "): " + sqlException.getMessage());
        }

        return false;
    }
}
