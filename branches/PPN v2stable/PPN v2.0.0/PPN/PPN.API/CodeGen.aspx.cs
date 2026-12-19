using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Text;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace PPN.API
{
    public partial class CodeGen : System.Web.UI.Page
    {

        #region "Events"


        #endregion
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!Page.IsPostBack)
            {
                
                LoadDDLs();
            }
        }

        protected void btnGo1_Click(object sender, EventArgs e)
        {
            if (ddlTableList.SelectedIndex == -1) throw new Exception();
            DataSet ds = dbConnection.LoadTableInfo(ddlTableList.SelectedValue);
            LoadGridView(ds);
            GenerateGetInputModel(ds, ddlTableList.SelectedValue);
            GenerateUpdateInputModel(ds, ddlTableList.SelectedValue);
            GenerateGetSP(ds, ddlTableList.SelectedValue);
            GenerateUpdateSP(ds, ddlTableList.SelectedValue);

        }

        #region "Methods"

        //Load Grid View
        private void LoadGridView(DataSet ds)
        {
            gvDataset.DataSource = ds.Tables[0];
            gvDataset.DataBind();
        }

        //Get casing ie. Camel & Pascal
        private string GetCasing(ref string dataType_Pascal, ref string dataType_Camel, string dataType)
        {
            string defaultVal = "";
            switch (dataType)
            {
                case "int":
                    dataType_Pascal = "Int";
                    dataType_Camel = "int";
                    defaultVal = "0";
                    break;
                case "float":
                    dataType_Pascal = "Float";
                    dataType_Camel = "double";
                    defaultVal = "0.0";
                    break;
                case "bit":
                    dataType_Pascal = "Bit";
                    dataType_Camel = "bool";
                    defaultVal = "1";
                    break;
                case "money":
                    dataType_Pascal = "Money";
                    dataType_Camel = "double";
                    defaultVal = "0.0";
                    break;
                case "datetime":
                    dataType_Pascal = "DateTime";
                    dataType_Camel = "DateTime";
                    defaultVal = "''";
                    break;
                case "date":
                    dataType_Pascal = "Date";
                    dataType_Camel = "DateTime";
                    defaultVal = "''";
                    break;
                default:
                    dataType_Pascal = "VarChar";
                    dataType_Camel = "string";
                    defaultVal = "''";
                    break;

            }
            return defaultVal;
        }

        //Load DDLs
        private void LoadDDLs()
        {
            DataSet ds = dbConnection.LoadTable();
            ddlTableList.DataSource = ds.Tables[0];
            ddlTableList.DataTextField = "TABLE_NAME";
            ddlTableList.DataValueField = "TABLE_NAME";
            ddlTableList.DataBind();

        }

        //Generate GEtInput Model
        private void GenerateGetInputModel(DataSet ds, string tableName)
        {
            StringBuilder sb = new StringBuilder();
            if (ds.Tables.Count > 0)
            {
                txtInputGetModel.Visible = true;
                sb.Append("public partial class " + tableName + "_GetInput {\n");
                string dataType_Pascal = "";
                string dataType_Camel = "";

                foreach (DataRow row in ds.Tables[0].Rows)
                {
                    GetCasing(ref dataType_Pascal, ref dataType_Camel, row["DATA_TYPE"].ToString());


                    sb.Append("[StoredProcAttributes.Name(\"" + row["COLUMN_NAME"].ToString() + "\")]\n");
                    sb.Append("[StoredProcAttributes.ParameterType(System.Data.SqlDbType." + dataType_Pascal + ")]\n");
                    sb.Append("public " + dataType_Camel + " " + row["COLUMN_NAME"].ToString() + " { get; set; }\n\n");

                }
                sb.Append("[StoredProcAttributes.Name(\"PageNumber\")]\n");
                sb.Append("[StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]\n");
                sb.Append("public int PageNumber { get; set; }\n\n");


                sb.Append("[StoredProcAttributes.Name(\"PageSize\")]\n");
                sb.Append("[StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]\n");
                sb.Append("public int PageSize { get; set; }\n\n");

                sb.Append("[StoredProcAttributes.Name(\"ShowAll\")]\n");
                sb.Append("[StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]\n");
                sb.Append("public int ShowAll { get; set; }\n\n");
                sb.Append(" }\n");

                txtInputGetModel.InnerText = sb.ToString();
            }
        }

        //Generate Update Input Model
        private void GenerateUpdateInputModel(DataSet ds, string tableName)
        {
            StringBuilder sb = new StringBuilder();
            if (ds.Tables.Count > 0)
            {
                txtInputUpdateModel.Visible = true;
                sb.Append("public partial class " + tableName + "_UpdateInput {\n");
                string dataType_Pascal = "";
                string dataType_Camel = "";

                sb.Append("[StoredProcAttributes.Name(\"ActionType\")]\n");
                sb.Append("[StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]\n");
                sb.Append("public string ActionType { get; set; }\n\n");

                foreach (DataRow row in ds.Tables[0].Rows)
                {
                    GetCasing(ref dataType_Pascal, ref dataType_Camel, row["DATA_TYPE"].ToString());


                    sb.Append("[StoredProcAttributes.Name(\"" + row["COLUMN_NAME"].ToString() + "\")]\n");
                    sb.Append("[StoredProcAttributes.ParameterType(System.Data.SqlDbType." + dataType_Pascal + ")]\n");
                    sb.Append("public " + dataType_Camel + " " + row["COLUMN_NAME"].ToString() + " { get; set; }\n\n");

                }
                sb.Append("[StoredProcAttributes.Name(\"ReturnPrimaryID\")]\n");
                sb.Append("[StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]\n");
                sb.Append("[StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]\n");
                sb.Append("public string ReturnPrimaryID { get; set; }\n\n");

                sb.Append("[StoredProcAttributes.Name(\"MsgType\")]\n");
                sb.Append("[StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]\n");
                sb.Append("[StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]\n");
                sb.Append("public string MsgType { get; set; }\n\n");

                sb.Append("[StoredProcAttributes.Name(\"MsgText\")]\n");
                sb.Append("[StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]\n");
                sb.Append("[StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]\n");
                sb.Append("public string MsgText { get; set; }\n\n");


                sb.Append(" }\n");

                txtInputUpdateModel.InnerText = sb.ToString();
            }
        }

        //Generate Get SP
        private void GenerateGetSP(DataSet ds, string tableName)
        {
            StringBuilder sb = new StringBuilder();
            if (ds.Tables.Count > 0)
            {
                txtInputGetSP.Visible = true;
                DataRow primaryOrDefault = GetPrimaryOrDefaultRow(ds.Tables[0]);
                string tblInitial = tableName.Substring(0, 1).ToUpper();

                sb.Append(GetHeader("GET", tableName, ds.Tables[0]));

                //Start of GET Procedure
                sb.Append("CREATE PROCEDURE [dbo].[sp." + tableName + ".Get]\n");
                sb.Append("(\n");
                for (int index = 0; index < ds.Tables[0].Rows.Count; index++)
                {
                    sb.Append("\t");
                    if (index > 0) { sb.Append(","); }
                    sb.Append(Get_("", ds.Tables[0].Rows[index]) + "\n");
                }

                sb.Append("\t,@PageNumber INT = 1\n");
                sb.Append("\t,@ShowDeleted SMALLINT = 0\n");
                sb.Append("\t,@PageSize INT = 20\n");
                sb.Append("\t,@ShowAll INT = 0\n");

                sb.Append(") AS \n");
                sb.Append("BEGIN\n\n");
                sb.Append("\tDECLARE @TotalRecords INT = 0;\n");
                sb.Append("\tWITH TMP_TBL AS\n");
                sb.Append("\t(\n");
                sb.Append("\tSELECT\n");
                sb.Append("\t(ROW_NUMBER() OVER(ORDER BY " + tblInitial + ".[" + primaryOrDefault["COLUMN_NAME"] + "]))  AS RowNumber\n");
                sb.Append("\t," + tblInitial + "." + primaryOrDefault["COLUMN_NAME"] + "\n");
                sb.Append("\tFROM\n");
                sb.Append("\t[dbo].[" + tableName + "] " + tblInitial + " WITH(NOLOCK)\n");
                sb.Append("\tWHERE \n");
                for (int index = 0; index < ds.Tables[0].Rows.Count; index++)
                {
                    sb.Append("\t\t");
                    if (index > 0)
                    {
                        sb.Append("AND ");
                    }
                    sb.Append("(" + Get_("ISNULL_VAL", ds.Tables[0].Rows[index]) + " OR " + tblInitial + "." + ds.Tables[0].Rows[index]["COLUMN_NAME"] + " = " + Get_("PARAM", ds.Tables[0].Rows[index]) + ")\n");
                    //sb.Append(Get_("ISNULL_ALL", ds.Tables[0].Rows[index]) + "\n");
                }
                sb.Append("\t\tAND (O.DeletedDate IS NULL OR (@ShowDeleted = 1))\n");
                sb.Append("\t)\n\n\n");
                sb.Append("\tSELECT\n");
                sb.Append("\t\tRowNumber\n");
                for (int index = 0; index < ds.Tables[0].Rows.Count; index++)
                {
                    sb.Append("\t\t,ISNULL(" + DateToStr(tblInitial + ".[" + ds.Tables[0].Rows[index]["COLUMN_NAME"].ToString() + "]", ds.Tables[0].Rows[index]["DATA_TYPE"].ToString().ToUpper()) + "," + Get_("DEF_VAL", ds.Tables[0].Rows[index]) + ") AS " + ds.Tables[0].Rows[index]["COLUMN_NAME"].ToString() + "\n");
                }
                sb.Append("\t\n");
                sb.Append("\tINTO #TBL_" + tableName + "\n");
                sb.Append("\tFROM \n");
                sb.Append("\tTMP_TBL T\n\n");
                sb.Append("\t INNER JOIN \n\n");
                sb.Append("\t[dbo].[" + tableName + "] " + tblInitial + "  WITH(NOLOCK) ON " + tblInitial + "." + primaryOrDefault["COLUMN_NAME"] + " = T." + primaryOrDefault["COLUMN_NAME"] + "\n\n");
                sb.Append("\t SELECT * FROM #TBL_" + tableName + "\n");
                sb.Append("\t WHERE \n");
                sb.Append("\t (@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))\n");
                sb.Append("\t AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))\n");
                sb.Append("\t -- Finally Bind Pagination Info\n");
                sb.Append("\t SELECT @TotalRecords = COUNT(1) FROM #TBL_" + tableName + "\n\n");
                sb.Append("\t SELECT\n");
                sb.Append("\t @PageNumber AS PageNumber\n");
                sb.Append("\t ,@PageSize AS PageSize\n");
                sb.Append("\t ,@TotalRecords AS TotalRecords\n");
                sb.Append("\t ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages\n");

                sb.Append("END\n");
                txtInputGetSP.InnerText = sb.ToString();
            }
        }

        //Generate Update SP
        private void GenerateUpdateSP(DataSet ds, string tableName)
        {
            StringBuilder sb = new StringBuilder();
            if (ds.Tables.Count > 0)
            {
                DataRow primaryOrDefault = GetPrimaryOrDefaultRow(ds.Tables[0]);
                string tblInitial = tableName.Substring(0, 1).ToUpper();

                txtInputUpdateSP.Visible = true;
                sb.Append(GetHeader("UPDATE", tableName, ds.Tables[0]));
                sb.Append("CREATE PROCEDURE [dbo].[sp." + tableName + ".Update]\n");
                sb.Append("(\n");
                sb.Append("\t@ActionType VARCHAR(10)\n");
                for (int index = 0; index < ds.Tables[0].Rows.Count; index++)
                {
                    sb.Append("\t," + Get_("", ds.Tables[0].Rows[index]) + "\n");
                }
                sb.Append("\t,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT\n");
                sb.Append("\t,@MsgType	VARCHAR(10) =	NULL OUTPUT\n");
                sb.Append("\t,@MsgText	VARCHAR(100) =	NULL OUTPUT\n");

                sb.Append(") AS \n");
                sb.Append("BEGIN\n\n");


                sb.Append("IF (\n");
                sb.Append("\t(@ActionType <> 'ADD')\n");
                sb.Append("\tAND NOT EXISTS (SELECT 1 FROM [dbo].[" + tableName + "] WHERE [" + primaryOrDefault["COLUMN_NAME"] + "] = " + Get_("PARAM", primaryOrDefault) + ")\n");
                sb.Append(")\n");
                sb.Append("BEGIN\n");
                sb.Append("\tSET @ReturnPrimaryID = ''\n");
                sb.Append("\tSET @MsgType='ERROR'\n");
                sb.Append("\tSET @MsgText='Record does not exist.'\n");
                sb.Append("\tRETURN;\n");
                sb.Append("END\n");
                sb.Append("IF (@ActionType <> 'DELETE')\n");
                sb.Append("\tBEGIN\n");
                sb.Append("\t\tIF (@ActionType = 'ADD')\n");
                sb.Append("\t\t\tBEGIN\n");
                sb.Append("\t\t\t\tINSERT INTO [dbo].["+tableName+"]\n");
                sb.Append("\t\t\t\t(\n");
                for (int index = 0; index < ds.Tables[0].Rows.Count; index++)
                {
                    sb.Append("\t\t\t\t\t");
                    if (index > 0) { sb.Append(","); }
                    sb.Append("["+ds.Tables[0].Rows[index]["COLUMN_NAME"] + "]\n");
                }
                sb.Append("\t\t\t\t)\n");
                sb.Append("\t\t\t\tVALUES\n");
                sb.Append("\t\t\t\t(\n");
                for (int index = 0; index < ds.Tables[0].Rows.Count; index++)
                {
                    sb.Append("\t\t\t\t\t");
                    if (index > 0) { sb.Append(","); }
                    sb.Append( Get_("PARAM", ds.Tables[0].Rows[index]) + "\n");
                }
                sb.Append("\t\t\t\t)\n\n");
                sb.Append("\t\t\t\tSET @ReturnPrimaryID = CONVERT(VARCHAR(25),@@IDENTITY)\n");
                sb.Append("\t\t\t\tSET @MsgType='OK'\n");
                sb.Append("\t\t\t\tSET @MsgText='Data added successfully.'\n");
                sb.Append("\t\t\tEND\n");
                sb.Append("\t\tELSE IF (@ActionType = 'UPDATE')\n");
                sb.Append("\t\t\tBEGIN\n");
                sb.Append("\t\t\t\tUPDATE [dbo].["+tableName+"]\n");
                sb.Append("\t\t\t\tSET\n");
                for (int index = 0; index < ds.Tables[0].Rows.Count; index++)
                {
                    sb.Append("\t\t\t\t\t");
                    if (index > 0) { sb.Append(","); }
                    sb.Append("[" + ds.Tables[0].Rows[index]["COLUMN_NAME"] + "] = ");
                    sb.Append("CASE WHEN " + Get_("ISNULL_VAL", ds.Tables[0].Rows[index]) + " THEN [" + ds.Tables[0].Rows[index]["COLUMN_NAME"] + "] ELSE " + Get_("PARAM", ds.Tables[0].Rows[index]) + " END\n");
                }
                sb.Append("\t\t\t\tWHERE "+primaryOrDefault["COLUMN_NAME"]+" = "+Get_("PARAM",primaryOrDefault)+"\n\n\n");
                sb.Append("\t\t\t\tSET @ReturnPrimaryID = CONVERT(VARCHAR(25)," + Get_("PARAM", primaryOrDefault) + ")\n");
                sb.Append("\t\t\t\tSET @MsgType='OK'\n");
                sb.Append("\t\t\t\tSET @MsgText='Data edited successfully.'\n");
                sb.Append("\t\t\tEND\n");
                sb.Append("\tEND\n");
                sb.Append("ELSE\n");
                sb.Append("\tBEGIN\n");
                sb.Append("\t\tUPDATE [dbo].[" + tableName + "]\n");
                sb.Append("\t\tSET \n");
                sb.Append("\t\t\t[IsActive] = 0\n");
                sb.Append("\t\t\t,[DeletedDate] = @DeletedDate\n");
                sb.Append("\t\tWHERE " + primaryOrDefault["COLUMN_NAME"] + " = " + Get_("PARAM", primaryOrDefault) + "\n");
                sb.Append("\t\tSET @ReturnPrimaryID = CONVERT(VARCHAR(25)," + Get_("PARAM", primaryOrDefault) + ")\n");
                sb.Append("\t\tSET @MsgType='OK'\n");
                sb.Append("\t\tSET @MsgText='Data deleted successfully.'\n");
                sb.Append("\tEND\n");

                sb.Append("END\n");

                txtInputUpdateSP.InnerText = sb.ToString();
            }
        }

        //Get Header Information
        private string GetHeader(string spType, string tableName, DataTable dt)
        {

            string headerText = "";

            headerText += "/*\n";

            headerText += "Created by:      Prashant\n";
            headerText += "Created Date:    " + DateTime.Now.ToShortDateString() + "\n";
            headerText += "Desc:            " + ((spType == "GET") ? "To Get Data From " : "Update Data to ") + "[dbo].[" + tableName + "] \n";
            headerText += "Test: \n";
            if (spType != "GET")
            {
                headerText += "\nDECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)\n\n";
            }
            headerText += "EXEC [dbo].[sp." + tableName + "." + ((spType == "GET") ? "Get" : "Update") + "]\n";
            if (spType != "GET")
            {
                headerText += "@ActionType  = 'UPDATE'\n";
            }
            for (int index = 0; index < dt.Rows.Count; index++)
            {
                if (index > 0 || spType != "GET") { headerText += ","; }
                headerText += Get_("INIT", dt.Rows[index]) + "\n";
            }
            if (spType == "GET")
            {

                //Default Header Params
                headerText += ",@PageNumber = 1\n";
                headerText += ",@PageSize = 2\n";
                headerText += ",@ShowDeleted = 0\n";
                headerText += ",@ShowAll = 1\n";
            }
            else
            {
                //Default Header Params
                headerText += ",@ReturnPrimaryID = @ReturnPrimaryID OUTPUT\n";
                headerText += ",@MsgType =	@MsgType OUTPUT\n";
                headerText += ",@MsgText =	@MsgText OUTPUT\n\n";
                headerText += "SELECT @MsgType, @MsgText, @ReturnPrimaryID \n\n";
            }
            headerText += "*/\n\n";
            headerText += "/*\n";
            headerText += "Updated By: \n";
            headerText += "Change Log Date:\n";
            headerText += "Desc: \n";
            headerText += "*/\n\n";

            return headerText;
        }

        //Get Primary Row or Get default Row
        private DataRow GetPrimaryOrDefaultRow(DataTable dt)
        {
            DataRow primaryOrDefault = dt.Rows[0];
            foreach (DataRow row in dt.Rows)
            {
                if (row["PK"] == "YES") { primaryOrDefault = row; break; }
            }
            return primaryOrDefault;
        }

       /// <summary>
       /// Get is used to receive various objects while processing the request.
       /// </summary>
       /// <param name="type"></param>
       /// <param name="row"></param>
       /// <returns></returns>
        private string Get_(string type, DataRow row)
        {
            string returnVal = "";
            string variable = "@" + row["COLUMN_NAME"].ToString();
            string dataType = (row["DATA_TYPE"].ToString()).ToUpper();
            string tmpPascal = "", tmpCamel = "";
            string defaultValue = GetCasing(ref tmpPascal, ref tmpCamel, row["DATA_TYPE"].ToString());
            string charLength = "";
            int length = 0;
            int.TryParse(row["Length_Character"].ToString(), out length);

            if (length != 0)
            {
                if (length == -1) { charLength = "MAX"; }
                else { charLength = length.ToString(); }
            }

            switch (type)
            {
                case "PARAM":
                    returnVal = variable;
                    break;
                case "TYPE":
                    returnVal = dataType;
                    break;
                case "TYPE_LEN":
                    returnVal = dataType + (string.IsNullOrEmpty(charLength) ? "" : "(" + charLength + ")");
                    break;
                case "ISNULL":
                    returnVal = "ISNULL(" + variable + "," + defaultValue + ")";
                    break;
                case "ISNULL_VAL":
                    returnVal = "ISNULL(" + variable + "," + defaultValue + ") = " + defaultValue;
                    break;
                //case "ISNULL_ALL":
                //    returnVal = "(ISNULL(" + variable + "," + defaultValue + ") = " + defaultValue +  " OR " ;
                //    returnVal += row["COLUMN_NAME"].ToString() + ((length != 0) ? " LIKE '%'+" : " = ") + variable +  ((length != 0) ? "+'%'" : "") + ")";
                //    break;
                case "DEF_VAL":
                    returnVal = defaultValue;
                    break;
                case "INIT":
                    returnVal = variable + " = " + defaultValue;
                    break;
                default:
                    returnVal = variable + " " + dataType + (string.IsNullOrEmpty(charLength) ? "" : "(" + charLength + ")") + " = " + defaultValue;
                    break;
            }
            return returnVal;
        }

        //Cast Date To String
        private string DateToStr(string columnName, string columnType)
        {
            if (columnType == "DATE" || columnType == "DATETIME")
            {
                columnName = "CONVERT(VARCHAR(10)," + columnName + ",1)";
            }
            return columnName;
        }

        #endregion

    }


    public static class dbConnection
    {
        public static string GetSqlConnection()
        {
            return System.Configuration.ConfigurationManager.ConnectionStrings["PPNContext"].ConnectionString;

            //return System.Configuration.ConfigurationManager.ConnectionStrings["PPNContext"].ToString();
            //return "data source=RadiantServer,1433;initial catalog=DEV_392015;user id=sa;password=2014radiant!3;MultipleActiveResultSets=True;";
        }

        private static DataSet SelectRows(DataSet dataset,
            string queryString)
        {
            string connectionString = GetSqlConnection();

            using (SqlConnection connection =
                new SqlConnection(connectionString))
            {
                SqlDataAdapter adapter = new SqlDataAdapter();
                adapter.SelectCommand = new SqlCommand(
                    queryString, connection);
                adapter.Fill(dataset);
                return dataset;
            }
        }



        public static DataSet LoadTable()
        {
            string script = "SELECT TABLE_NAME FROM information_schema.tables ORDER BY TABLE_NAME";
            DataSet ds = new DataSet();
            return SelectRows(ds, script);
        }

        public static DataSet LoadTableInfo(string tableName)
        {
            string script = "SELECT C.COLUMN_NAME,DATA_TYPE,ISNULL(CHARACTER_MAXIMUM_LENGTH,0) AS Length_Character,ISNULL(T.IsPrimary,'NO') AS PK FROM INFORMATION_SCHEMA.COLUMNS C  LEFT JOIN (  SELECT TABLE_NAME, COLUMN_NAME,'YES' AS IsPrimary FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE WHERE OBJECTPROPERTY(OBJECT_ID(CONSTRAINT_SCHEMA+'.'+CONSTRAINT_NAME), 'IsPrimaryKey') = 1 AND TABLE_NAME = '" + tableName + "'  ) T	ON T.COLUMN_NAME = C.COLUMN_NAME WHERE C.TABLE_NAME = '" + tableName + "'";
            DataSet ds = new DataSet();
            return SelectRows(ds, script);
        }

    }

}