using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using System.Windows.Forms;

namespace ABAD_PROEL2D_MIDTERM_FINALS_
{
    public partial class AdminStudentDashboard : Form
    {
        public AdminStudentDashboard()
        {
            InitializeComponent();
            dgvStudents.CellBorderStyle = DataGridViewCellBorderStyle.Single;
            LoadData();
        }
        string connectionString = Database.ConnectionString;
        private string selectedStudentId;

        private void LoadData()
        {
            string sqlQuery_TotalCount = "SELECT COUNT(p.ProfileID) " +
                                   "FROM Profiles AS p " +
                                   "INNER JOIN Users AS u ON p.ProfileID = u.ProfileID " +
                                   "INNER JOIN Roles AS r ON u.RoleID = r.RoleID " +
                                   "WHERE r.RoleName = 'Student' AND p.Status = 'Active'";

            string sqlQuery_LoadData = "SELECT s.StudentID, p.FirstName, p.LastName, p.Age, p.Gender, p.Phone, p.Address, p.Email, ISNULL(p.Status, 'Unknown') AS Status " +
                                       "FROM Profiles AS p " +
                                       "INNER JOIN Users AS u ON p.ProfileID = u.ProfileID " +
                                       "INNER JOIN Roles AS r ON u.RoleID = r.RoleID " +
                                       "INNER JOIN Students AS s ON p.ProfileID = s.ProfileID " +
                                       "WHERE r.RoleName IN ('Student') AND p.Status = 'Active' " +
                                       "ORDER BY s.StudentID DESC";


            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                try
                {
                    conn.Open();

                    SqlCommand countCmd = new SqlCommand(sqlQuery_TotalCount, conn);
                    int activeTeacherCount = (int)countCmd.ExecuteScalar();
                    lblNumOfStud.Text = activeTeacherCount.ToString();

                    SqlDataAdapter dataAdapter = new SqlDataAdapter(sqlQuery_LoadData, conn);
                    DataTable dataTable = new DataTable();
                    dataAdapter.Fill(dataTable);

                    dgvStudents.AutoGenerateColumns = false;
                    dgvStudents.Columns.Clear();
                    dgvStudents.ReadOnly = true;

                    dgvStudents.Columns.Add("StudentID", "Student ID");
                    dgvStudents.Columns.Add("FirstName", "First Name");
                    dgvStudents.Columns.Add("LastName", "Last Name");
                    dgvStudents.Columns.Add("Age", "Age");
                    dgvStudents.Columns.Add("Gender", "Gender");
                    dgvStudents.Columns.Add("Phone", "Phone");
                    dgvStudents.Columns.Add("Address", "Address");
                    dgvStudents.Columns.Add("Email", "Email");
                    dgvStudents.Columns.Add("Status", "Status");

                    dgvStudents.Columns["Status"].Visible = false;




                    foreach (DataGridViewColumn col in dgvStudents.Columns)
                    {
                        if (dataTable.Columns.Contains(col.Name))
                        {
                            col.DataPropertyName = col.Name;
                        }
                    }

                    dgvStudents.DataSource = dataTable;
                }
                catch (Exception ex)
                {
                    MessageBox.Show("An error occurred: " + ex.Message, "Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
                }
            }
        }

        private void AdminStudentDashboard_Load(object sender, EventArgs e)
        {

        }

        private void guna2btnDashboard_Click(object sender, EventArgs e)
        {
            AdminDashboard adminDashboard = new AdminDashboard();
            adminDashboard.Show();
            this.Hide();
        }

        private void guna2btnStudent_Click(object sender, EventArgs e)
        {
            this.Show();
        }

        private void guna2btnTeacher_Click(object sender, EventArgs e)
        {
            AdminTeacherDashboard adminTeachers = new AdminTeacherDashboard();
            adminTeachers.Show();
            this.Hide();
        }

        private void guna2btnSubject_Click(object sender, EventArgs e)
        {
            AdminSubjectDashboard adminSubjects = new AdminSubjectDashboard();
            adminSubjects.Show();
            this.Hide();
        }

        private void guna2btnLogs_Click(object sender, EventArgs e)
        {
            AdminLogsDashboard adminLogs = new AdminLogsDashboard();
            adminLogs.Show();
            this.Hide();
        }

        private void guna2btnReports_Click(object sender, EventArgs e)
        {
            AdminReportDashboard adminReports = new AdminReportDashboard();
            adminReports.Show();
            this.Hide();
        }

        private void btnSearch_Click(object sender, EventArgs e)
        {
            string searchTerm = btnSearch.Text.Trim();

            if (string.IsNullOrEmpty(searchTerm))
            {
                LoadData();
                return;
            }

            bool isNumeric = int.TryParse(searchTerm, out int numericSearchTerm);
            bool isGender = searchTerm.Equals("Male", StringComparison.OrdinalIgnoreCase) || searchTerm.Equals("Female", StringComparison.OrdinalIgnoreCase);


            string sqlQuery = "SELECT s.StudentID, p.FirstName, p.LastName, p.Age, p.Gender, p.Phone, p.Address, p.Email, ISNULL(p.Status, 'Unknown') AS Status " +
                                       "FROM Profiles AS p " +
                                       "INNER JOIN Users AS u ON p.ProfileID = u.ProfileID " +
                                       "INNER JOIN Roles AS r ON u.RoleID = r.RoleID " +
                                       "INNER JOIN Students AS s ON p.ProfileID = s.ProfileID " +
                                       "WHERE r.RoleName IN ('Student') AND p.Status = 'Active' AND ";


            if (isNumeric)
            {
                sqlQuery += " (p.ProfileID = @searchVal OR p.Age = @searchVal)";
            }
            else if (isGender)
            {
                sqlQuery += " p.Gender = @searchVal";
            }
            else
            {
                sqlQuery += " (p.FirstName LIKE @searchVal OR p.LastName LIKE @searchVal OR p.Phone LIKE @searchVal OR p.Address LIKE @searchVal OR p.Email LIKE @searchVal OR p.Status LIKE @searchVal)";
            }

            sqlQuery += " ORDER BY s.StudentID DESC";

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                try
                {
                    conn.Open();
                    SqlDataAdapter dataAdapter = new SqlDataAdapter(sqlQuery, conn);

                    if (isNumeric)
                    {
                        dataAdapter.SelectCommand.Parameters.AddWithValue("@searchVal", numericSearchTerm);
                    }
                    else if (isGender)
                    {
                        dataAdapter.SelectCommand.Parameters.AddWithValue("@searchVal", searchTerm);
                    }
                    else
                    {
                        dataAdapter.SelectCommand.Parameters.AddWithValue("@searchVal", "%" + searchTerm + "%");
                    }

                    DataTable dataTable = new DataTable();
                    dataAdapter.Fill(dataTable);
                    dgvStudents.DataSource = dataTable;

                    if (dataTable.Rows.Count == 0)
                    {
                        MessageBox.Show("No users found matching your search criteria.", "No Results", MessageBoxButtons.OK, MessageBoxIcon.Information);
                    }
                }
                catch (Exception ex)
                {
                    MessageBox.Show("An error occurred during search: " + ex.Message, "Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
                }
            }
        }
        private void UpdateUserStatus(int profileId, string newStatus)
        {


            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                try
                {
                    conn.Open();
                    string updateQuery = "UPDATE Profiles SET Status = @newStatus WHERE ProfileID = @profileId";

                    using (SqlCommand cmd = new SqlCommand(updateQuery, conn))
                    {
                        cmd.Parameters.AddWithValue("@newStatus", newStatus);
                        cmd.Parameters.AddWithValue("@profileId", profileId);

                        int rowsAffected = cmd.ExecuteNonQuery();

                        if (rowsAffected > 0)
                        {
                            MessageBox.Show($"Student has been set to '{newStatus}'.", "Success", MessageBoxButtons.OK, MessageBoxIcon.Information);

                            LoadData();
                        }
                        else
                        {
                            MessageBox.Show("The status could not be updated.", "Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
                        }
                    }
                }
                catch (Exception ex)
                {
                    MessageBox.Show($"An error occurred while updating the database: {ex.Message}", "Database Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
                }
            }
        }


        string mailPattern = @"^[\w\.-]+@gmail\.com$";
        string phonePattern = @"^(?:\+63|0)?9\d{9}$";
        string agePattern = @"^(1[0-9]{2}|[1-9]?[0-9])$";

        private string selectedProfileId;
        public static bool IsValid(string input, string pattern)
        {
            return Regex.IsMatch(input, pattern);
        }

        private void label8_Click(object sender, EventArgs e)
        {

        }
    }
}
