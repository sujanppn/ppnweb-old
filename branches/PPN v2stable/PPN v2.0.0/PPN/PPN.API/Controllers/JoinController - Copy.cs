using PPN.API.Models.Organization;
using PPN.Entities.Models.Organization;
using PPN.Service.Lookups;
using PPN.Service.Organization;
using PPN.Service.User;
using Repository.Pattern.UnitOfWork;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Threading.Tasks;
using System.Web.Http;

namespace PPN.API.Controllers
{
    [RoutePrefix("api/Join")]
    public class JoinController : ApiController
    {
        private readonly IUnitOfWorkAsync _unitOfWorkAsync;
        private readonly IOrganizationInfoService _organizationInfoService;
        private readonly IOrgSeasonTeamService _orgSeasonTeamService;
        private readonly IOrgInvitationService _orgInvitationService;
        private readonly IOrganizationCoachService _organizationCoachService;
        private readonly IOrgPlayerService _orgPlayerService;
        private readonly IEligibleSeasonTeamService _eligibleSeasonTeamService;
        private readonly IUserProfileService _userProfileService;
        private readonly IMemberStatusService _memberStatusService;
        private readonly IAvailableStateService _availableStateService;
        //private readonly IOrganizationCoachService 
        //private readonly IEligibleSeasonTeamService
        //private readonly IOrgPlayerService 
        public JoinController(IUnitOfWorkAsync unitOfWorkAsync, IOrgInvitationService orgInvitationService, IOrganizationCoachService organizationCoachService,
                IOrgPlayerService orgPlayerService, IEligibleSeasonTeamService eligibleSeasonTeamService, IUserProfileService userProfileService,
                IMemberStatusService memberStatusService, IAvailableStateService availableStateService
            )
        {
            _unitOfWorkAsync = unitOfWorkAsync;
            _orgInvitationService = orgInvitationService;
            _organizationCoachService = organizationCoachService;
            _orgPlayerService = orgPlayerService;
            _eligibleSeasonTeamService = eligibleSeasonTeamService;
            _userProfileService = userProfileService;
            _memberStatusService = memberStatusService;
            _availableStateService = availableStateService;
        }

        [HttpPost]
        [Route("ByInvite")]
        public async Task<IHttpActionResult> ByInvite(object guid)
        {
            Guid invGuid;
            if (guid == null)
            {
                ModelState.AddModelError("", "Invalid invitation token.");
                return BadRequest(ModelState);
            }
            bool parsed = Guid.TryParse(guid.ToString(), out invGuid);
            if(!parsed)
            {
                ModelState.AddModelError("", "Invalid invitation token.");
            return BadRequest(ModelState);
            }




            if (parsed)
            {
                var orgInvitation = _orgInvitationService.Query(x => x.InvitationGuid == invGuid && x.IsActive && x.DeletedDate == null).Include(x => x.MemberType).Include(x => x.OrganizationInfo).Select().FirstOrDefault();

                if (orgInvitation == null)
                {
                    ModelState.AddModelError("", "Invalid invitation token.");
                    return BadRequest(ModelState);
                }
                if (orgInvitation.InviteStatus != "P" && orgInvitation.InviteStatus != "A")
                {
                    ModelState.AddModelError("", "Invitation is already used.");
                    return BadRequest(ModelState);
                }
                if (orgInvitation.ValidTill < DateTime.UtcNow)
                {
                    ModelState.AddModelError("", "Invitation is already expired.");
                    return BadRequest(ModelState);
                }
                var invitedUser = await Startup.UserManagerFactory().FindByEmailAsync(orgInvitation.InviteeEmail);
                if(invitedUser != null) // if the invited user is already PPN member, link user to organization
                {
                    switch (orgInvitation.MemberType.MemberTypeName)
                    {
                        case "Coach":
                            {
                                var orgCoach = _organizationCoachService.Query(x => x.UserId == invitedUser.UserId && x.IsActive && x.DeletedDate == null).Select().FirstOrDefault();
                                if (orgCoach == null)
                                {
                                    var activeMemberStatus = _memberStatusService.Query(x => x.StatusName == "Active" && x.IsActive && x.DeletedDate == null).Select(x => x.MemberStatusId).FirstOrDefault();
                                    // Add user to OrganizationCoach
                                    //var userProfile = _userProfileService.Query(x => x.UserId == invitedUser.UserId && x.DeletedDate == null).Select().FirstOrDefault();
                                    var availableState = _availableStateService.Query(x => x.IsActive && x.AvailState == "Available").Select().FirstOrDefault();
                                    orgCoach = new OrganizationCoach()
                                        {
                                            AvailableId = availableState.AvailableId,
                                            CoachRoleId = null,
                                            CoachType = "FT",
                                            ContractStatusId = null,
                                            CreatedBy = invitedUser.UserId,
                                            CreatedDate = DateTime.UtcNow,
                                            IsActive = true,
                                            JoinDate = DateTime.UtcNow,
                                            JoinStatus = "M",
                                            LastRosterDate = null,
                                            LastStatus = null,
                                            MemberStatusId = activeMemberStatus,
                                            OrganizationId = orgInvitation.OrganizationId,
                                            ReferredBy = orgInvitation.CreatedBy,
                                            ReleaseDate = null,
                                            ReportTo = orgInvitation.OrganizationInfo.UserId,
                                            SportsId = orgInvitation.OrganizationInfo.DefaultSportsId,
                                            UserId = invitedUser.UserId
                                        };
                                    _organizationCoachService.Insert(orgCoach);
                                }
                            }
                            break;
                        case "Guest Coach":
                            {
                                var orgCoach = _organizationCoachService.Query(x => x.UserId == invitedUser.UserId && x.IsActive && x.DeletedDate == null).Select().FirstOrDefault();
                                if (orgCoach == null)
                                {
                                    var activeMemberStatus = _memberStatusService.Query(x => x.StatusName == "Active" && x.IsActive && x.DeletedDate == null).Select(x => x.MemberStatusId).FirstOrDefault();
                                    // Add user to OrganizationCoach
                                    var userProfile = _userProfileService.Query(x => x.UserId == invitedUser.UserId && x.DeletedDate == null).Select().FirstOrDefault();
                                    orgCoach = new OrganizationCoach()
                                    {
                                        AvailableId = userProfile.AvailableId,
                                        CoachRoleId = null,
                                        CoachType = "GS",
                                        ContractStatusId = null,
                                        CreatedBy = invitedUser.UserId,
                                        CreatedDate = DateTime.UtcNow,
                                        IsActive = true,
                                        JoinDate = DateTime.UtcNow,
                                        JoinStatus = "G",
                                        LastRosterDate = null,
                                        LastStatus = null,
                                        MemberStatusId = activeMemberStatus,
                                        OrganizationId = orgInvitation.OrganizationId,
                                        ReferredBy = orgInvitation.CreatedBy,
                                        ReleaseDate = null,
                                        ReportTo = orgInvitation.OrganizationInfo.UserId,
                                        SportsId = orgInvitation.OrganizationInfo.DefaultSportsId,
                                        UserId = invitedUser.UserId
                                    };
                                    _organizationCoachService.Insert(orgCoach);
                                }
                            }
                            break;
                        case "Player":
                            {
                                var orgPlayer = _orgPlayerService.Query(x => x.UserId == invitedUser.UserId && x.IsActive && x.DeletedDate == null).Select().FirstOrDefault();
                                if (orgPlayer == null)
                                {
                                    var activeMemberStatus = _memberStatusService.Query(x => x.StatusName == "Active" && x.IsActive && x.DeletedDate == null).Select(x => x.MemberStatusId).FirstOrDefault();
                                    // Add user to OrganizationCoach
                                    var userProfile = _userProfileService.Query(x => x.UserId == invitedUser.UserId && x.DeletedDate == null).Select().FirstOrDefault();
                                    orgPlayer = new OrgPlayer()
                                    {
                                        ContractStatusId = null,
                                        CreatedBy = invitedUser.UserId,
                                        CreatedDate = DateTime.UtcNow,
                                        IsActive = true,
                                        JoinDate = DateTime.UtcNow,
                                        JoinStatus = "M",
                                        LastRosterDate = null,
                                        LastStatus = null,
                                        MemberStatusId = activeMemberStatus,
                                        MemberTypeId = orgInvitation.MemberTypeId,
                                        OrganizationId = orgInvitation.OrganizationId,
                                        ReferredBy = orgInvitation.CreatedBy,
                                        ReleaseDate = null,
                                        SportsId = orgInvitation.OrganizationInfo.DefaultSportsId,
                                        UserId = invitedUser.UserId
                                    };
                                    _orgPlayerService.Insert(orgPlayer);
                                }
                            }
                            break;
                        case "TryOut Player":
                            {
                                var orgPlayer = _orgPlayerService.Query(x => x.UserId == invitedUser.UserId && x.IsActive && x.DeletedDate == null).Select().FirstOrDefault();
                                if (orgPlayer == null)
                                {
                                    var activeMemberStatus = _memberStatusService.Query(x => x.StatusName == "Active" && x.IsActive && x.DeletedDate == null).Select(x => x.MemberStatusId).FirstOrDefault();
                                    // Add user to OrganizationCoach
                                    var userProfile = _userProfileService.Query(x => x.UserId == invitedUser.UserId && x.DeletedDate == null).Select().FirstOrDefault();
                                    orgPlayer = new OrgPlayer()
                                    {
                                        ContractStatusId = null,
                                        CreatedBy = invitedUser.UserId,
                                        CreatedDate = DateTime.UtcNow,
                                        IsActive = true,
                                        JoinDate = DateTime.UtcNow,
                                        JoinStatus = "T",
                                        LastRosterDate = null,
                                        LastStatus = null,
                                        MemberStatusId = activeMemberStatus,
                                        MemberTypeId = orgInvitation.MemberTypeId,
                                        OrganizationId = orgInvitation.OrganizationId,
                                        ReferredBy = orgInvitation.CreatedBy,
                                        ReleaseDate = null,
                                        SportsId = orgInvitation.OrganizationInfo.DefaultSportsId,
                                        UserId = invitedUser.UserId
                                    };
                                    _orgPlayerService.Insert(orgPlayer);
                                }
                            }
                            break;
                        default:
                            break;
                    }
                    orgInvitation.InviteStatus = "J";
                    orgInvitation.UpdatedBy = invitedUser.UserId;
                    orgInvitation.UpdatedDate = DateTime.UtcNow;
                    _orgInvitationService.Update(orgInvitation);
                    _unitOfWorkAsync.SaveChanges();
                    
                    return Ok(new ProcessOrgInvitationModel() { IsConnected = true});
                }

                orgInvitation.InviteStatus = "A";
                orgInvitation.UpdatedDate = DateTime.UtcNow;
                _orgInvitationService.Update(orgInvitation);
                _unitOfWorkAsync.SaveChanges();

                var result = new ProcessOrgInvitationModel();
                result.MemberTypeId =  orgInvitation.MemberTypeId;
                result.MemberType = orgInvitation.MemberType.MemberTypeName;
                result.Email = orgInvitation.InviteeEmail;
                result.InviteGuid = orgInvitation.InvitationGuid;
                result.IsConnected = false;

                return Ok(result);
            }

            ModelState.AddModelError("", "Invalid invitation token.");
            return BadRequest(ModelState);
        }
    }
}
