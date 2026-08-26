import java.util.*;
import java.io.*;
import java.sql.*;

public class Weather {
    //class variables
    private static String url, user, password;
    private static Connection dbConnection;
    static Scanner input;
    //create a scanner to take input
    //create a variable to point to a file who's location is relative to the project
    private static File inputFile = new File("cs425-program/connect.txt");
    //check if the file exists, if not, throw an expection
    public static void main(String[] args) throws Exception {
        //load the sql database
        //Statement query = new Statement();
        // url = "jdbc:mysql://localhost:3306/cs425proj";
        // user = "user";
        // password = "qsc123456";
        //needs: create, read, update, delete
        //part 2: set operators (union, interset, etc.), 
        //        set membership (find entities in a set), 
        //        set comparison, 
        //        subqueries with WITH, 
        //        advanced aggregate functions, 
        //        OLAP queries
        //also needs: GUI
        //attempt to connect to database
        System.out.println("connecting...");
        if(!inputFile.exists()){
            throw new FileNotFoundException("missing connect.txt");
        }
        //read the input file
        input = new Scanner(inputFile);
        //read the file, line by line
        while(input.hasNext()){
            try {
                url = input.nextLine();
                user = input.nextLine();
                password = input.nextLine();
            } catch (NoSuchElementException ex){
                //on a nothing input, stop the file reading loop
                System.out.println("missing the url, user, or password");
                break;
            }
        }
        input = new Scanner(System.in);
        try(Connection dbConnection = DriverManager.getConnection(url, user, password)){
            System.out.println("connected to database!");
        } catch(SQLException e) {
            System.err.println("did not connect to database!");
            System.err.println("");
            e.printStackTrace();
            System.exit(1);
        }
        dbConnection = DriverManager.getConnection(url, user, password);
        //call the main menu
        menu();
    }

    public static void menu(){
        //create variables to hold the inputs
        String answer;
        boolean isExiting = false;
        //program will keep running as long as the user doesn't exit
        while (!isExiting) {
            //print for user to read and choose
            System.out.println("");
            System.out.println("Weather Data Program");
            System.out.println("Type a number representing an option below and hit enter");
            System.out.println("1: Search data");
            System.out.println("2: Edit data");
            //hidden due to not being implemented
            //System.out.println("3: Open a SQL file");
            System.out.println("4: Exit the program");
            //ask for user input
            answer = input.nextLine();
            //use switch to determine which menu function to call
            switch (answer) {
                case "1":
                    sqlSearch();
                    break;
                case "2":
                    sqlEdit();
                    break;
                case "3":
                    loadFile();
                    break;
                case "4":
                    //exiting program
                    isExiting = true;
                    input.close();
                    System.exit(0);
            }
        }
    }

    //menu when the user picks option 1
    public static void sqlSearch(){
        //create variables
        String query = "", answer, answer2, answer3, stateAns, countyAns, startAns, endAns;
        ArrayList<String> inputs = new ArrayList<String>();
        Boolean isPicking = true;
        //print for user to read and choose
        System.out.println("");
        System.out.println("Searching");
        System.out.println("Type a number representing an option below and hit enter");
        System.out.println("1: Search data (simple)");
        System.out.println("2: Search data (full)");
        System.out.println("3: Specific search");
        System.out.println("4: Rank stats");
        System.out.println("5: Data aggergated");
        System.out.println("6: Find min, avg, max");
        System.out.println("7: Warnings");
        System.out.println("8: Go back");
        answer = input.nextLine();
        //use switch to determine how to generate query
        switch (answer) {
            case "1":
                System.out.println("Current: Search data (simple)");
                query = "SELECT * FROM weather_in_county_simple";
                break;
            case "2":
                System.out.println("Current: Search data (full)");
                query = "SELECT * FROM weather_in_county_full";
                break;
            case "3":
                System.out.println("Current: Specific search");
                query = "SELECT * FROM ";
                while (isPicking){
                    answer2 = getTable(3);
                    inputs.add(answer2);
                    query += answer2 + " ";
                    System.out.println("want to join another table? (input y if yes)");
                    answer2 = input.nextLine();
                    if(answer2.equals("y")){
                        query += "NATURAL JOIN ";
                    } else {
                        isPicking = false;
                    }
                }
                // query = "SELECT * FROM";
                // "SELECT * from temperature_status t, uv_index_status u WHERE t.located_county = u.located_county AND t.located_state = u.located_state AND t.dated = u.dated";
                // break;
                break;
            case "4":
                System.out.println("Current: Rank stats");
                query = "SELECT *, PERCENT_RANK() OVER (ORDER BY ";
                answer2 = getTable(3);
                System.out.println("type in a column that is a float or int type, available columns are " + getColumns(answer2));
                query += input.nextLine() + " ASC) AS srank FROM " + answer2;
                break;
            case "5":
                System.out.println("Current: Data Aggergated");
                query = "SELECT located_state, located_county, ";
                answer2 = getTable(3);
                System.out.println("type in a function and a column in the function that is a float or int type");
                System.out.println("available columns are " + getColumns(answer2));
                System.out.println("available functions are MAX(), MIN(), AVG(), SUM(), COUNT()");
                System.out.println("example: MAX(temperature)");
                System.out.println("for multiple entries, place a comma between entries");
                System.out.println("example: MAX(temperature), MIN(temperature)");
                query += input.nextLine() + " FROM " + answer2;
                break;
            case "6":
                System.out.println("Find min, avg, max");
                query += "WITH tempTable (min, avg, max) AS (SELECT ";
                answer2 = getTable(3);
                System.out.println("type in a column that is a float or int type");
                System.out.println("available columns are " + getColumns(answer2));
                answer3 = input.nextLine();
                query += "MIN(" + answer3 + "), AVG(" + answer3 + "), MAX(" + answer3 + ") FROM " + answer2 + ") SELECT located_county, located_state, min, avg, max FROM " + answer2 + ", tempTable";

                break;
            case "7":
                System.out.println("Current: Warnings");
                query = "SELECT * FROM warning_status";
                break;
            default:
                //if option 7 is picked, go back to the previous menu
                return;
        }
        //handle WHERE part of query
        switch (answer){
            case "4":
                stateAns = getState(1);
                countyAns = getCounty(1);
                break;
            default:
                stateAns = getState(2);
                countyAns = getCounty(2);
        }
        startAns = getDate(1);
        endAns = getDate(2);
        switch (answer){
            case "1":
                query += applyFilters(stateAns, countyAns, startAns, endAns, true);
                break;
            case "2":
                query += applyFilters(stateAns, countyAns, startAns, endAns, true);
                break;
            case "3":
                query += applyFilters(stateAns, countyAns, startAns, endAns, false);
                System.out.println(query.contains("WHERE"));
                if (!query.contains("WHERE")){
                    query += applyAttributeLimits(inputs, true);
                } else {
                    query += applyAttributeLimits(inputs, false);
                }
                break;
            case "4":
                query += applyFilters(stateAns, countyAns, startAns, endAns, false);
                query += " ORDER BY srank"; 
                break;
            case "5":
                query += applyFilters(stateAns, countyAns, startAns, endAns, false);
                query += " GROUP BY located_state, located_county ORDER BY located_state, located_county";
                break;
            case "6":
                query += applyFilters(stateAns, countyAns, startAns, endAns, false);
                query += " GROUP BY located_state, located_county, min, avg, max ORDER BY located_state, located_county, min, avg, max";
                break;
            default:
                query += applyFilters(stateAns, countyAns, startAns, endAns, false);
        }
        query += ";";
        //submit query  
        System.out.println("running query");
        queryView(dbConnection, query);

    }

    public static void sqlEdit(){
        //create variables
        String query = "", table = "", answer, stateAns, countyAns, startAns, endAns=null;
        //create column input variables
        String input1 = "", input2 = "", input3 = "", input4 = "", input5 = "";
        //print for user to read and choose
        System.out.println("");
        System.out.println("Editing");
        System.out.println("Type a number representing an option below and hit enter");
        System.out.println("1: Add data");
        System.out.println("2: Edit data");
        System.out.println("3: Delete data");
        System.out.println("4: Go back");
        //ask for user input
        answer = input.nextLine();
        //use switch to determine what query to generate
        switch (answer) {
            case "1":
                System.out.println("Current: Adding data");
                query = "INSERT INTO ";
                break;
            case "2":
                System.out.println("Current: Editing data");
                query = "UPDATE ";
                break;
            case "3":
                System.out.println("Current: Deleting data");
                query = "DELETE FROM ";
                break;
            default:
                //if option 4 is picked, go back to the previous menu
                return;
        }
        //ask for location and date
        stateAns = getState(1);
        countyAns = getCounty(1);
        //if check for adding query
        switch (answer) {
            case "1":
                startAns = getDate(3);
                break;
            default:
                startAns = getDate(1);
                endAns = getDate(2);
        }
        //ask for table to add to query
        table = getTable(2);
        query += table;
        //switch for options 1 and 2, DELETE doesn't need more query work here
        switch (answer) {
            case "1":
                //add to query
                query += " VALUES ";
                //get columns for the table
                ArrayList<String> columns = getColumns(table);
                System.out.println("you can write nothing and hit enter to leave a value out");
                //for each column, ask for input
                //while (addingInputs){
                //empty inputs
                input1 = input2 = input3 = input4 = input5 = "";
                for(int i=0; i<columns.size(); i += 2){
                    System.out.println("input a value for the column "+ columns.get(i));
                    System.out.println("type a " + columns.get(i+1));
                    // if checks current column being inputted
                    switch (i) {
                        case 0:
                            input1 = input.nextLine();
                            break;
                        case 2:
                            input2 = input.nextLine();
                            break;
                        case 4:
                            input3 = input.nextLine();
                            break;
                        case 6:
                            input4 = input.nextLine();
                            break;
                        case 8:
                            input5 = input.nextLine();
                    }
                    

                }
                //add start
                query += "('" + countyAns + "', '" + stateAns + "', " + startAns + ", ";
                //each if checks if it's valid to add a variable for the amount of columns given
                query += nullInputCheckForAddingData(input1, true);
                if (columns.size() >= 4){
                    query += nullInputCheckForAddingData(input2, false);
                }
                if (columns.size() >= 6){
                    query += nullInputCheckForAddingData(input3, false);
                }
                if (columns.size() >= 8){
                    query += nullInputCheckForAddingData(input4, false);
                }
                if (columns.size() >= 10){
                    query += nullInputCheckForAddingData(input5, false);
                }
                query += ")";
                //}
                // (value1...), (value1...);
                break;
            case "2":
            //add to query
                query += " SET ";
                columns = getColumns(table);
                for(int i=0; i<columns.size(); i += 2){
                    System.out.println("input a value for the column "+ columns.get(i));
                    System.out.println("type a " + columns.get(i+1));
                    if (i==0){
                        input1 = input.nextLine();
                        query += columns.get(i) + " = " + input1;
                    }
                    if (i==2){
                        input2 = input.nextLine();
                        query += ", " + columns.get(i) + " = " + input2;
                    }
                    if (i==4){
                        input3 = input.nextLine();
                        query += ", " + columns.get(i) + " = " + input3;
                    }
                    if (i==6){
                        input4 = input.nextLine();
                        query += ", " + columns.get(i) + " = " + input4;
                    }
                    if (i==8){
                        input5 = input.nextLine();
                        query += ", " + columns.get(i) + " = " + input5;
                    }
                }
                // SET column1 = val1, column2 = val2, ... 
                // [WHERE cond];
                break;
        }
        //handle WHERE part of query, excludes one since that's not part of the query
        switch (answer){
            case "2":
                query += applyFiltersEdit(stateAns, countyAns, startAns, endAns);
                break;
            case "3":
                query += applyFiltersEdit(stateAns, countyAns, startAns, endAns);
        }
        query += ";";
        //submit query
        switch (answer){
            case "1":
                String otherQuery = "INSERT IGNORE INTO at VALUES (" + startAns + "); ";
                System.out.println("adding date to recorded dates");
                queryExecute(dbConnection, otherQuery);

        }
        System.out.println("running query");
        queryExecute(dbConnection, query);
    }

    //get stuff functions

    private static String getCounty(int message){
        String answer;
        switch (message) {
            case 1:
                System.out.println("Type in your county");
                break;
            case 2:
                System.out.println("Type in any amount of counties, each county seperated with a comma");
        }

        //ask for input
        answer = input.nextLine();
        // changes answer to null if blank
        if (answer== ""){
            answer = null;
        } else {
            //replace to allow the query to function with IN
            answer = answer.replace(",", "','");
            answer = answer.replace(", ", "', '");
            answer = answer.replace(" ,", "' ,'");
        }
        return answer;
    }

    private static String getState(int message){
        String answer;
        switch (message) {
            case 1:
                System.out.println("Type in your state");
                break;
            case 2:
                System.out.println("Type in any amount of states, each state seperated with a comma");
        }
        //ask for input
        answer = input.nextLine();
        // changes answer to null if blank
        if (answer== ""){
            answer = null;
        } else {
            //replace to allow the query to function with IN
            answer = answer.replace(",", "','");
            answer = answer.replace(", ", "', '");
            answer = answer.replace(" ,", "' ,'");
        }
        return answer;
    }

    private static String getDate(int message){
        String answer, inputDate = "";
        //print message based on given variable, used to change the expected use of the date
        switch (message) {
            case 1:
                System.out.println("Type in the date you want to be the start of the range");
                break;
            case 2:
                System.out.println("Type in the date you want to be the end of the range");
                break;
            case 3:
                System.out.println("Type in the specific time and date");
                break;
        }
        System.out.println("Type in the year (YYYY, 1970-2038), don't put in anything to skip this date input");
        //ask for input
        answer = input.nextLine();
        //each if statement is to allow to skip putting in a date
        if (answer != ""){
            inputDate += answer;
        } else {
            return null;
        }
        System.out.println("Type in the month (MM, 01-12)");
        answer = input.nextLine();
        if (answer != ""){
            inputDate += "-" + answer;
        }
        System.out.println("Type in the day (DD, 01-31, actual limit based on month)");
        answer = input.nextLine();
        if (answer != ""){
            inputDate += "-" + answer;
        }
        System.out.println("Type in the hour (HH, 00-23)");
        answer = input.nextLine();
        if (answer != ""){
            inputDate += " " + answer;
        }
        System.out.println("Type in the minute (MM, 00-59)");
        answer = input.nextLine();
        if (answer != ""){
            inputDate += ":" + answer;
        }
        System.out.println("Type in the second (SS, 00-59)");
        answer = input.nextLine();
        if (answer != ""){
            inputDate += ":" + answer;
        }
        //check if the user put nothing for the date
        if (inputDate == ""){
            inputDate = null;
            return inputDate;
        }
        return "'"+inputDate+"'";
    }

    private static String getTable(int message){
        //function variables
        String answer, tables = "";
        //print message based on given variable, used to change the expected use of the tables
        if (message == 1) {    
            System.out.println("Type in any number(s) for the weather stats you want to view");
        }
        if (message == 2) {    
            System.out.println("Type in one number for the weather stats you want to edit");
        }
        if (message == 3) {    
            System.out.println("Type in one number for the weather stats you want to search");
        }
        System.out.println("1: temperature");
        System.out.println("2: uv index");
        System.out.println("3: pressure");
        System.out.println("4: sky cover");
        System.out.println("5: wind");
        System.out.println("6: precipitation");
        //ask for input
        answer = input.nextLine();
        //add tables based on input
        if(answer.equals("1")){
            tables += "temperature_status";
        }
        if(answer.equals("2")){
            tables += "uv_index_status";
        }
        if(answer.equals("3")){
            tables += "pressure_status";
        }
        if(answer.equals("4")){
            tables += "sky_cover_status";
        }
        if(answer.equals("5")){
            tables += "wind_status";
        }
        if(answer.equals("6")){
            tables += "precipitation_status";
        }
        if (tables == ""){
            throw new InputMismatchException("you must input at least one table");
        }
        return tables;
    }

    private static ArrayList<String> getColumns(String table){
        ArrayList<String> columns = new ArrayList<String>();
        //add columns and type of column based on given table
        if(table.equals("temperature_status")){
            columns.add("humidity");
            columns.add("float");
            columns.add("temperature");
            columns.add("float"); 
            columns.add("heat_index"); 
            columns.add("float");
            columns.add("dew_point");
            columns.add("float");  
        }
        if(table.equals("uv_index_status")){
            columns.add("uv_index");
            columns.add("int (0 or above)");   
        }
        if(table.equals("pressure_status")){
            columns.add("pressure");
            columns.add("float (0 or above)"); 
        }
        if(table.equals("sky_cover_status")){
            columns.add("sky_cover");
            columns.add("float (0-1)"); 
        }
        if(table.equals("wind_status")){
            columns.add("wind_speed");
            columns.add("float (0 or above)"); 
            columns.add("wind_direction");
            columns.add("float (0-360)"); 
        }
        if(table.equals("precipitation_status")){
            columns.add("rain_chance");
            columns.add("float (0-1)"); 
            columns.add("rain_inches");
            columns.add("float (0 or above)");  
            columns.add("snow_chance");
            columns.add("float (0-1)");  
            columns.add("snow_inches");
            columns.add("float (0 or above)"); 
            columns.add("has_thunder");
            columns.add("boolean (TRUE or FALSE)");   
        }
        if(table.equals("warning_status")){
            columns.add("warning_name");
            columns.add("string");
            columns.add("warning_end_time");  
            columns.add("date (YYYY-MM-DD HH:MM:SS)");
        }
        return columns;
    }

    //do stuff functions
    
    private static String applyFilters(String stateAns, String countyAns, String startAns, String endAns, Boolean isView){
        //function variables
        String filterQuery = "";
        //checks stateAns and countyAns to determine what query to add
        if (stateAns != null && countyAns != null){
            //the isView boolean allows switching between primary key names to allow selecting without errors
            if (isView){
                filterQuery += " WHERE state IN ('" + stateAns + "') AND county_name IN ('" + countyAns + "')";
            } else {
                filterQuery += " WHERE located_state IN ('" + stateAns + "') AND located_county IN ('" + countyAns + "')";
            }
        } else if (countyAns != null){
            if (isView){
                filterQuery += " WHERE county_name IN ('" + countyAns + "')";
            } else {
                filterQuery += " WHERE located_county IN ('" + countyAns + "')";
            }
        } else if (stateAns != null){
            if (isView){
                filterQuery += " WHERE state IN ('" + stateAns + "')";
            } else {
                filterQuery += " WHERE located_state IN ('" + stateAns + "')";
            }
        }
        //check if user skipped state and county and dates to avoid syntax error
        if (stateAns == null && countyAns == null && (startAns != null || endAns != null)){
            filterQuery += "WHERE ";
        } else if (startAns != null || endAns != null) {
            filterQuery += " AND ";
        }
        //checks startAns and endAns to determine what query to add
        if(startAns != null && endAns != null){
            if (isView){
                filterQuery += "record_date BETWEEN " + startAns + " AND " + endAns;
            } else {
                filterQuery += "dated BETWEEN " + startAns + " AND " + endAns;
            }
        } else if (startAns != null){
            if (isView){
                filterQuery += "record_date >= " + startAns;
            } else {
                filterQuery += "dated >= " + startAns;
            }
        } else if (endAns != null){
            if (isView){
                filterQuery += "record_date < " + endAns;
            } else {
                filterQuery += "dated >= " + startAns;
            }
        }
        return filterQuery;
    }

    private static String applyFiltersEdit(String stateAns, String countyAns, String startAns, String endAns){
        //function variables
        String filterQuery = "";
        //checks stateAns and countyAns to determine what query to add
        if (stateAns != null && countyAns != null){
            filterQuery += " WHERE located_state = '" + stateAns + "' AND located_county = '" + countyAns + "'";
        } else if (countyAns != null){
            filterQuery += " WHERE located_county = '" + countyAns + "'";
        } else if (stateAns != null){
            filterQuery += " WHERE located_state = '" + stateAns + "'";
        }
        //check if user skipped state and county and dates to avoid syntax error
        if (stateAns == null && countyAns == null && (startAns != null || endAns != null)){
            filterQuery += "WHERE ";
        } else if (startAns != null || endAns != null) {
            filterQuery += " AND ";
        }
        //checks startAns and endAns to determine what query to add
        if(startAns != null && endAns != null){
            filterQuery += "dated BETWEEN " + startAns + " AND " + endAns;
        } else if (startAns != null){
            filterQuery += "dated >= " + startAns;
        } else if (endAns != null){
            filterQuery += "dated < " + endAns;
        }
        return filterQuery;
    }

    private static String applyAttributeLimits(ArrayList<String> inputs, Boolean addWhere){
        String items = "", limiting = "";
        //get columns
        for(int i=0; i<inputs.size(); i++){
            items += getColumns(inputs.get(i)) + ", ";
        }
        System.out.println("usable columns for searching are " + items);
        System.out.println("type limits as <column> <comparison> <value>");
        System.out.println("where columns are listed above, comparisons are =, <, >, !=(not equal), >=, <=, and the expected value is after each column listed");
        System.out.println("example: temperature >= 34");
        System.out.println("for multiple attributes to limit, add a 'AND' with spaces around it between each limit");
        System.out.println("example: temperature >= 34 AND dew_point < 20");
        limiting = input.nextLine();
        //append based on previous responses to the WHERE statement questions
        if (!limiting.equals("") && addWhere){
            limiting = "WHERE " + limiting;
        } else if (!limiting.equals("")){
            limiting = "AND " + limiting;
        }
        return limiting;
    }

    private static String nullInputCheckForAddingData(String input, Boolean isFirst){
        String item = "";
        //(1st, 2nd, 3rd, ...)
        //if a item is first, it doesn't need a comma
        if (!isFirst) {
            item += ", ";
        }
        if (input != ""){
            return item + input;
        } else {
            //no input = null
            return item + "NULL";
        }
    }

    //use for database editing
    private static void queryExecute(Connection con, String query){
        try (Statement statement = con.createStatement()){
            //execute query
            statement.executeUpdate(query);
            //message to tell user
            System.out.println("query successfully executed");
        } catch(SQLException e) {
            //print out error query
            System.out.println("bad query!");
            System.out.println(query);
            //print out error
            System.out.println(e);
        }
    }

    //use for database viewing
    private static void queryView(Connection con, String query){
        try (Statement statement = con.createStatement()){
            //execute query
            ResultSet result = statement.executeQuery(query);
            ResultSetMetaData resultMeta = result.getMetaData();
            //message to tell user
            System.out.println("query successfully executed");
            for (int i = 1; i <= resultMeta.getColumnCount(); i++){
                    System.out.print(resultMeta.getColumnName(i) + ", ");
                }
                System.out.println();
            while(result.next()){
                for (int i = 1; i <= resultMeta.getColumnCount(); i++){
                    System.out.print(result.getObject(i) + ", ");
                }
                System.out.println();
            }
        } catch(SQLException e) {
            //print out error query
            System.out.println("bad query!");
            System.out.println(query);
            //print out error
            System.out.println(e);
        }
    }

    private static void loadFile(){
        //unfinished, will load sql queries
    }
}

