package src;
import java.io.BufferedReader;
import java.io.FileReader;
import java.io.IOException;
import java.math.BigDecimal;

public class ReadEmp {
    public static void main(String[] args) throws IOException {
        int count = 0;
        BigDecimal total = BigDecimal.ZERO;
        BufferedReader reader = new BufferedReader(new FileReader("data/employees.txt"));
        String line;
        while ((line = reader.readLine()) != null) {
            String id = line.substring(0, 4);
            String name = line.substring(4, 14);
            BigDecimal salary = new BigDecimal(line.substring(14, 21)).movePointLeft(2);
            count++;
            total = total.add(salary);
            System.out.println(id + " " + name + " " + salary);
        }
        reader.close();
        System.out.printf("EMPLOYEES READ : %03d%n", count);
        System.out.printf("TOTAL SALARY : %,12.2f%n", total);
    }
}