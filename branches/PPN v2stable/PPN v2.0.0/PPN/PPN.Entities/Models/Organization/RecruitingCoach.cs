using Repository.Pattern.Ef6;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using CodeFirstStoredProcs;
using PPN.Entities.Models.Coach;
using PPN.Entities.Models.Sports;
using PPN.Entities.StoredProcedures.Models.Lookup;

namespace PPN.Entities.Models.Organization
{
    public class RecruitingCoach : Entity
    {
        public int RecruitingCoachId { get; set; }
        public string CoachName { get; set; }
        public int? OrganizationId { get; set; }
        public string Address { get; set; }
        public string PhoneNo { get; set; }
        public string Email { get; set; }
        public string Institute { get; set; }
        public int? CoachTitleId { get; set; }
        public int? SportsId { get; set; }
        public string Notes { get; set; }
        public int CreatedBy { get; set; }
        public DateTime CreatedDate { get; set; }
        public CoachTitleModel CoachTitle { get; set; }
        public SportsType SportsType { get; set; }
    }

    public class RecruitingEmailUpdateInput
    {
        [StoredProcAttributes.Name("EmailSubject")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string EmailSubject { get; set; }

        [StoredProcAttributes.Name("EmailText")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string EmailText { get; set; }

        [StoredProcAttributes.Name("EmailAttachment")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string EmailAttachment { get; set; }

        [StoredProcAttributes.Name("ToCoachIds")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ToCoachIds { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string ReturnPrimaryID { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(100)]
        public string MsgText { get; set; }
    }

    public class RecruitingEmailModel
    {
        public string EmailSubject { get; set; }
        public string EmailText { get; set; }
        public int? SendBy { get; set; }
        public string SendByName { get; set; }
        public DateTime? SendDate { get; set; }
        public string ToCoachIds { get; set; }
        public string ToCoachNames { get; set; }
        public int RecruitingEmailId { get; set; }
    }

    public class RecruitingEmailPagination : PaginationModel
    {
        public List<RecruitingEmailModel> RecruitingEmails { get; set; }
    }

    public class RecruitingEmailDetail  
    {
        public RecruitingEmailModel RecruitingEmail { get; set; }
        public List<RecruitingMemberModel> Members { get; set; }
        public List<RecruitingCoachListModel> RecruitingCoachList { get; set; }  

    }

    public class RecruitingMemberModel
    {
        public int? MemberId { get; set; }
        public string MemberName { get; set; }
        public string MemberType { get; set; }
        public string MemberTypeFullName { get; set; }
        		

    }

    public class RecruitingCoachListModel
    {
        public string RecruitingCoachId { get; set; }
        public string RecruitingCoachName{get; set; }
    }
      



}
