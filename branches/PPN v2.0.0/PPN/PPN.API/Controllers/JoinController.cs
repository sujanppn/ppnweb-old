using System;
using System.Threading.Tasks;
using System.Web.Http;
using PPN.Entities.StoredProcedures.Models;
using PPN.Service.User;
using System.Linq;
using PPN.Service.Notification;
using PPN.API.ViewModelService;
using PPN.Entities.StoredProcedures.Models.Scheduler;
using PPN.Service.Scheduler;
using System.Collections.Generic;
using PPN.API.ViewModel;

namespace PPN.API.Controllers
{
    [RoutePrefix("api/Join")]
    public class JoinController : ApiController
    {

        private readonly IOrganizationInfoService _organizationInfoService;
        private readonly INotificationTemplateService _notificationTemplateService;
        private readonly INotificationViewService _notificationViewService;
        private readonly ITaskService _taskService;
        private readonly INotificationViewModelService _notificationViewModelService;
        private readonly IOrgPlayerViewModelService _orgPlayerViewModelService;
        private readonly IOrganizationViewModelService _organizationViewModelService;

        public JoinController(IOrganizationInfoService organizationInfoService, INotificationTemplateService notificationTemplateService,
            INotificationViewService notificationViewService, ITaskService taskService,INotificationViewModelService notificationViewModelService,
            IOrgPlayerViewModelService orgPlayerViewModelService, IOrganizationViewModelService organizationViewModelService)
        //:base(noticeReceiverService, unitOfWorkAsync, notificationService)
        {
            _organizationInfoService = organizationInfoService;
            _notificationTemplateService = notificationTemplateService;
            _notificationViewService = notificationViewService;
            _taskService = taskService;
            _notificationViewModelService = notificationViewModelService;
            _orgPlayerViewModelService = orgPlayerViewModelService;
            _organizationViewModelService = organizationViewModelService;
        }
        [AllowAnonymous]
        [HttpGet]
        [Route("ByInvite/{id}")]
        public async Task<IHttpActionResult> ByInvite(string id)
        {
            var returnmodel = new CommonResponseModel();

            Guid invGuid;
            if (id == null)
            {
                ModelState.AddModelError("", "Invalid invitation token.");
                return BadRequest(ModelState);
            }
            bool parsed = Guid.TryParse(id.ToString(), out invGuid);
            if (!parsed)
            {
                ModelState.AddModelError("", "Invalid invitation token.");
                return BadRequest(ModelState);
            }

            var model = new OrgInvitationUpdateModel();
            model.InvitationGuid = invGuid;
            _organizationInfoService.UpdateOrgInvitation(ref model);

            if (model.MsgType == "ERROR")
            {
                ModelState.AddModelError("", model.MsgText);
                return BadRequest(ModelState);
            }

            switch (model.MsgStatus)
            {
                case "OP_REPEAT":
                    break;
                case "DATE_EXPIRED":
                    break;
                case "ACCEPTED":
                    break;
                case "JOINED":
                    //var memberTypeShortName = _memberTypeService.Query(x => x.MemberTypeId == model.MemberTypeId && x.DeletedDate == null).Select(x => x.ShortName).FirstOrDefault();
                    if (model.JoinType == "CO" || model.JoinType == "GC")
                    {
                        var coach = _organizationInfoService.GetOrgCoachByInviteId(model.InvitationGuid.ToString());
                        _notificationViewModelService.SendOrgCoachAddedNotif(coach);
                    }

                    else if(model.JoinType=="PL")
                    {
                        var player = _orgPlayerViewModelService.GetOrgPlayerByInviteId(model.InvitationGuid.ToString());
                        //var AdminCoachList = _organizationViewModelService.OrgAdminCoachListGet(player.OrganizationId);
                        var AdminCoachList = _organizationViewModelService.OrgAdminCoachListGetByCode(player.OrganizationId);
                        
                        _notificationViewModelService.SendNewPlayerSignedUpNotification(AdminCoachList, player.FullName, player.OrganizationName);
                    }
                    break;

            }
            return Ok(model);
        }

        [AllowAnonymous]
        [HttpGet]
        [Route("InviteTryOut/{id}")]
        public async Task<IHttpActionResult> InviteTryOut(string id)
        {
            Guid invGuid;
            if (id == null)
            {
                ModelState.AddModelError("", "Invalid invitation token.");
                return BadRequest(ModelState);
            }
            bool parsed = Guid.TryParse(id.ToString(), out invGuid);
            if (!parsed)
            {
                ModelState.AddModelError("", "Invalid invitation token.");
                return BadRequest(ModelState);
            }

            var model = new TryoutInvitationUpdateModel();
            model.InvitationGuid = invGuid;
            _taskService.UpdateTryoutInvitation(ref model);
            return Ok();
            //if (model.MsgType == "OK") return Ok(model);
            //ModelState.AddModelError("",model.MsgText);
            //return BadRequest(ModelState);
        }
    }
}
