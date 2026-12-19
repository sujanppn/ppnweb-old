using System;
using System.Data;
using CodeFirstStoredProcs;

namespace PPN.Entities.StoredProcedures.Models.Org
{

    public partial class OrgSeasonUpdateInput
    {
        
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("SeasonId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SeasonId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("SeasonName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SeasonName { get; set; }

        [StoredProcAttributes.Name("SeasonStartDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? SeasonStartDate { get; set; }

        [StoredProcAttributes.Name("SeasonEndDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? SeasonEndDate { get; set; }


        [StoredProcAttributes.Name("RegisterStartDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime2)]
        public DateTime? RegisterStartDate { get; set; }

        [StoredProcAttributes.Name("RegisterEndDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime2)]
        public DateTime? RegisterEndDate { get; set; }


        [StoredProcAttributes.Name("SeasonState")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SeasonState { get; set; }
        [StoredProcAttributes.Name("SeasonColor")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SeasonColor { get; set; }


        [StoredProcAttributes.Name("IsActive")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsActive { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }
        

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string ReturnPrimaryID { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }

    }


    //public partial class OrgSeasonUpdateInput
    //{
    //    [StoredProcAttributes.Name("ActionType")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
    //    public string ActionType { get; set; }

    //    [StoredProcAttributes.Name("SeasonId")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.Int)]
    //    public int SeasonId { get; set; }

    //    [StoredProcAttributes.Name("OrganizationId")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.Int)]
    //    public int OrganizationId { get; set; }

    //    [StoredProcAttributes.Name("SeasonName")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
    //    public string SeasonName { get; set; }

    //    [StoredProcAttributes.Name("SeasonStartMonth")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.TinyInt)]
    //    public byte SeasonStartMonth { get; set; }

    //    [StoredProcAttributes.Name("SeasonStartDay")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.TinyInt)]
    //    public byte SeasonStartDay { get; set; }

    //    [StoredProcAttributes.Name("SeasonEndMonth")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.TinyInt)]
    //    public byte SeasonEndMonth { get; set; }

    //    [StoredProcAttributes.Name("SeasonEndDay")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.TinyInt)]
    //    public byte SeasonEndDay { get; set; }

    //    [StoredProcAttributes.Name("RegisterStartMonth")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.TinyInt)]
    //    public byte RegisterStartMonth { get; set; }

    //    [StoredProcAttributes.Name("RegisterStartDay")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.TinyInt)]
    //    public byte RegisterStartDay { get; set; }

    //    [StoredProcAttributes.Name("RegisterEndMonth")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.TinyInt)]
    //    public byte RegisterEndMonth { get; set; }

    //    [StoredProcAttributes.Name("RegisterEndDay")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.TinyInt)]
    //    public byte RegisterEndDay { get; set; }

    //    [StoredProcAttributes.Name("IsActive")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
    //    public bool IsActive { get; set; }

    //    [StoredProcAttributes.Name("UserId")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.Int)]
    //    public int UserId { get; set; }

    //    [StoredProcAttributes.Name("CreatedBy")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.Int)]
    //    public int? CreatedBy { get; set; }

    //    [StoredProcAttributes.Name("CreatedDate")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
    //    public DateTime? CreatedDate { get; set; }

    //    [StoredProcAttributes.Name("UpdatedBy")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.Int)]
    //    public int? UpdatedBy { get; set; }

    //    [StoredProcAttributes.Name("UpdatedDate")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
    //    public DateTime? UpdatedDate { get; set; }

    //    [StoredProcAttributes.Name("DeletedBy")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.Int)]
    //    public int? DeletedBy { get; set; }

    //    [StoredProcAttributes.Name("DeletedDate")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
    //    public DateTime? DeletedDate { get; set; }

    //    [StoredProcAttributes.Name("ReturnPrimaryID")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
    //    [StoredProcAttributes.Direction(ParameterDirection.Output)]
    //    [StoredProcAttributes.Size(200)]
    //    public string ReturnPrimaryID { get; set; }

    //    [StoredProcAttributes.Name("MsgType")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
    //    [StoredProcAttributes.Direction(ParameterDirection.Output)]
    //    [StoredProcAttributes.Size(200)]
    //    public string MsgType { get; set; }

    //    [StoredProcAttributes.Name("MsgText")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
    //    [StoredProcAttributes.Direction(ParameterDirection.Output)]
    //    [StoredProcAttributes.Size(200)]
    //    public string MsgText { get; set; }

    //}

}
