using System;
using System.Collections.Generic;
using System.Data;
using CodeFirstStoredProcs;
using PPN.Entities.StoredProcedures.Models.Lookup;
using System.ComponentModel.DataAnnotations.Schema;

namespace PPN.Entities.StoredProcedures.Models.User
{


    public class GoalInputModel
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("PlayerGoalId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PlayerGoalId { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("GoalName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string GoalName { get; set; }

        [StoredProcAttributes.Name("PBTemplateCategoryId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PBTemplateCategoryId { get; set; }

        [StoredProcAttributes.Name("PBActivityId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PBActivityId { get; set; }

        [StoredProcAttributes.Name("InitialMeasurement")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal? InitialMeasurement { get; set; }

        [StoredProcAttributes.Name("TargetMeasurement")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal? TargetMeasurement { get; set; }

        [StoredProcAttributes.Name("MeasurementTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? MeasurementTypeId { get; set; }

        [StoredProcAttributes.Name("MeasurementUnitId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? MeasurementUnitId { get; set; }

        [StoredProcAttributes.Name("StartDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? StartDate { get; set; }

        [StoredProcAttributes.Name("TargetDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? TargetDate { get; set; }

        [StoredProcAttributes.Name("IsComplete")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsComplete { get; set; }


        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string ReturnPrimaryID { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(100)]
        public string MsgText { get; set; }
    }

    public class GoalDetailModel
    {


        public int PlayerGoalId { get; set; }
        public string GoalName { get; set; }
        public int PBTemplateCategoryId { get; set; }
        public string PBTemplateCategoryName { get; set; }
        public int PBActivityId { get; set; }
        public decimal? InitialMeasurement { get; set; }
        public decimal? TargetMeasurement { get; set; }
        public int? MeasurementTypeId { get; set; }
        public string MeasurementTypeName { get; set; }
        public int? MeasurementUnitId { get; set; }
        public string MeasurementUnitName { get; set; }
        public string MeasurementShortName { get; set; }
        public DateTime? StartDate { get; set; }
        public DateTime? TargetDate { get; set; }

        public DateTime? LastMeasuredDate { get; set; }
        public decimal? LastMeasuredValue { get; set; }
        public bool? IsComplete { get; set; }

    }

    public class GoalPagination : PaginationModel
    {
        public List<GoalDetailModel> Goals { get; set; }
    }


    public class GoalMeasurementInputModel
    {

        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("PlayerGoalMeasurementId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PlayerGoalMeasurementId { get; set; }

        [StoredProcAttributes.Name("PlayerGoalId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PlayerGoalId { get; set; }

        [StoredProcAttributes.Name("MeasuredDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? MeasuredDate { get; set; }

        [StoredProcAttributes.Name("MeasuredValue")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal? MeasuredValue { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string ReturnPrimaryID { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(100)]
        public string MsgText { get; set; }
    }

    public class GoalMeasurementDetailModel
    {
        public int PlayerGoalMeasurementId { get; set; }
        public DateTime MeasuredDate { get; set; }
        public decimal MeasuredValue { get; set; }

        [NotMapped]
        public string MeasuredDateDisplayFormat
        {
            get
            {
               return this.MeasuredDate.ToLocalTime().ToShortDateString();
               
            }
        }
    }

    public class GoalMeasurementPagination : PaginationModel
    {
        public List<GoalMeasurementDetailModel> GoalMeasurement { get; set; }
    }

    public class GoalPaginationInputModel
    {

        [StoredProcAttributes.Name("PlayerGoalId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PlayerGoalId { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("GoalName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string GoalName { get; set; }

        [StoredProcAttributes.Name("PBTemplateCategoryId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PBTemplateCategoryId { get; set; }

        [StoredProcAttributes.Name("PBActivityId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PBActivityId { get; set; }

        [StoredProcAttributes.Name("InitialMeasurement")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal? InitialMeasurement { get; set; }

        [StoredProcAttributes.Name("TargetMeasurement")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal? TargetMeasurement { get; set; }

        [StoredProcAttributes.Name("MeasurementTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? MeasurementTypeId { get; set; }

        [StoredProcAttributes.Name("MeasurementUnitId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? MeasurementUnitId { get; set; }

        [StoredProcAttributes.Name("StartDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime2)]
        public DateTime? StartDate { get; set; }

        [StoredProcAttributes.Name("TargetDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime2)]
        public DateTime? TargetDate { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageSize { get; set; }

        [StoredProcAttributes.Name("ShowDeleted")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool ShowDeleted { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool ShowAll { get; set; }

    }

    public class GoalMeasurementPaginationInputModel
    {

        [StoredProcAttributes.Name("PlayerGoalMeasurementId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PlayerGoalMeasurementId { get; set; }

        [StoredProcAttributes.Name("PlayerGoalId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PlayerGoalId { get; set; }


        [StoredProcAttributes.Name("MeasuredDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime2)]
        public DateTime? MeasuredDate { get; set; }

        [StoredProcAttributes.Name("MeasuredValue")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal? MeasuredValue { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageSize { get; set; }

        [StoredProcAttributes.Name("ShowDeleted")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool ShowDeleted { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool ShowAll { get; set; }

    }


}
