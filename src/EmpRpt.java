package src;

import java.io.BufferedReader;
import java.io.FileReader;
import java.io.FileWriter;
import java.io.IOException;
import java.io.PrintWriter;
import java.math.BigDecimal;

public class EmpRpt {
    public static void main(String[] args) throws IOException {
        int count = 0;
        BigDecimal total = BigDecimal.ZERO;
        BufferedReader reader = new BufferedReader(new FileReader("data/employees.txt"));
        PrintWriter writer = new PrintWriter(new FileWriter("data/salary-report-java.txt"));
        String line;
        while ((line = reader.readLine()) != null) {
            String id = line.substring(0, 4);
            String name = line.substring(4, 14);
            BigDecimal salary = new BigDecimal(line.substring(14, 21)).movePointLeft(2);
            count++;
            total = total.add(salary);
            writer.printf("%s  %s  %,9.2f%n", id, name, salary);
        }
        writer.printf("TOTAL SALARY    : %,12.2f%n", total);
        reader.close();
        writer.close();
        System.out.printf("RECORDS WRITTEN: %03d%n", count);
    }
}
