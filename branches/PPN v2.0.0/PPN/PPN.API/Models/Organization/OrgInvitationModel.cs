using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using PPN.API.Helper;
using PPN.Entities.StoredProcedures.Models.Lookup;

namespace PPN.API.Models.Organization
{


    public class OrgInvitationViewModel
    {
        public string Email { get; set; }
        public string MemberType { get; set; }
        public string Team { get; set; }
        public string Status { get; set; }
        public DateTime Date { get; set; }
        public string JoinType { get; set; }
        public int Id { get; set; }
        public DateTime? ReinviteDate { get; set; }

    }

    public class OrgAllowEditPlayerProfileModel
    {
        public int OrganizationId { get; set; }
        public bool AllowEdit { get; set; }
    }

    public class OrgCoachAllowEditPlayerProfileModel
    {
        public int OrganizationId { get; set; }
        public int CoachUserId { get; set; }
        public int PlayerUserId { get; set; }
        public bool CoachIsChecked { get; set; }
    }
    public class OrgInvitationModel
    {
        public int OrgInvitationId { get; set; }
        public int OrganizationId { get; set; }
        public int? UserId { get; set; }
        public Int16 MemberTypeId { get; set; }// -- 'PL' PLAYER, 'CO' COACH, 'TM' TEAM MANAGER, 'SP' SPONSOR
        public string TeamCode { get; set; }
        public List<TagsInputModel> InviteeEmail { get; set; }

        public string JoinType { get; set; }

        public virtual List<string> InviteeEmailList
        {
            get
            {


                var list = new List<string>();
                foreach (var item in InviteeEmail)
                {
                    if (UtilityHelpers.IsValidEmail(item.text))
                        list.Add(item.text);
                }
                return list;
            }

            //get
            //{
            //    string[] lines = Regex.Split(InviteeEmail, ",");

            //    var list = new List<string>();
            //    foreach (var item in lines)
            //    {
            //        if(UtilityHelpers.IsValidEmail(item))
            //            list.Add(item);
            //    }
            //    return list;
            //}
        }


    }

    public class ProcessOrgInvitationModel
    {
        public Guid InviteGuid { get; set; }
        public string Email { get; set; }
        public int MemberTypeId { get; set; }
        public string MemberType { get; set; }
        public bool IsConnected { get; set; }
    }

    public class OrgInvitationParamModel
    {
        [Required(ErrorMessage = "Invalid Organization")]
        public int organizationId { get; set; }
        public int? Page { get; set; }
        public int? PageSize { get; set; }
        public string Field { get; set; }
        public string Dir { get; set; }

        public string SearchText { get; set; }
    }

    public class OrgInvitationPaginationModel
    {
        public IEnumerable<OrgInvitationViewModel> OrgInvitations { get; set; }
        public Pagination Pagination { get; set; }
    }
}