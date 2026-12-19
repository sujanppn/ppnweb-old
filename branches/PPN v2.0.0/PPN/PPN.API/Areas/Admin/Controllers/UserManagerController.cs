using System;
using System.Collections.Generic;
using System.Linq;
using System.Text.RegularExpressions;
using System.Web.Configuration;
using System.Web.Mvc;
using PPN.API.Helper;
using PPN.API.Models.Kendoui;
using PPN.Entities.Models.User;
using PPN.Entities.StoredProcedures.Models;
using PPN.Service.Organization;
using PPN.Service.User;
using Repository.Pattern.UnitOfWork;

namespace PPN.API.Areas.Admin.Controllers
{
    [Authorize(Roles = "Admin, SubAdmin")]
    public class UserManagerController : Controller
    {
        private readonly IUserInfoService _userInfoService;

        private readonly IUnitOfWorkAsync _unitOfWork;
        private readonly IOrganizationInfoService _organizationInfoService;
        private readonly IOrgInvitationService _orgInvitationService;
        public UserManagerController(IUserInfoService userInfoService, IUnitOfWorkAsync unitOfWorkAsync, IOrganizationInfoService organizationInfoService, IOrgInvitationService orgInvitationService)
        {
            _userInfoService = userInfoService;
            _unitOfWork = unitOfWorkAsync;
            _organizationInfoService = organizationInfoService;
            _orgInvitationService = orgInvitationService;
        }

        public ActionResult Index()
        {
            return RedirectToAction("List");
        }

        public ActionResult List()
        {

            var ddl = _organizationInfoService.GetAllOrganizationDdl().OrderBy(x => x.Value);
            ViewBag.OrganizationList = ddl;//new SelectList(ddl, ddl.FirstOrDefault());
            return View();
        }

        [HttpGet]
        public SelectList OrganizationDdl()
        {
            var ddl = _organizationInfoService.GetAllOrganizationDdl().OrderBy(x => x.Value);

            return new SelectList(ddl, ddl.FirstOrDefault());
        }
        public class UserSearchModel
        {
            public string SearchText { get; set; }
            public int? OrganizationId { get; set; }
            public string UserType { get; set; }
        }

        [HttpPost]
        public ActionResult UserList(DataSourceRequest command, UserSearchModel model)
        {
            var orgid = 0;
            if (model.OrganizationId != null && model.OrganizationId > 0)
                orgid = Convert.ToInt32(model.OrganizationId);
            var users = _userInfoService.GetAllUsers(model.SearchText, command.Page, command.PageSize, orgid, model.UserType);
            var gridModel = new DataSourceResult
            {
                Data = users,
                Total = users.TotalCount
            };
            return new JsonResult
            {
                Data = gridModel
            };
        }

        public ActionResult Edit(int id)
        {
            var data = _userInfoService.GetById(id);
            if (data == null)
                data = new UserInfo();
            data.UserPassword = "";
            //No email found with the specified id
            //   return RedirectToAction("List");
            return View(data);
        }
        [HttpPost, ActionName("Edit")]
        [FormValueRequired("changepassword")]
        public ActionResult ChangePassword(UserInfo model)
        {

            if (string.IsNullOrEmpty(model.UserPassword))
            {
                ModelState.AddModelError("", "Password is Required");
                return View(model);
            }
            var user = _userInfoService.Find(model.UserId);
            user.UserPassword = EncryptionHelper.Encrypt(model.UserPassword);
            _userInfoService.Update(user);
            _unitOfWork.SaveChanges();
            return RedirectToAction("Edit", new { id = model.Id });
        }

        [ValidateInput(false)]
        [HttpPost, ActionName("Edit")]
        [ParameterBasedOnFormName("save-continue", "continueEditing")]
        [FormValueRequired("save", "save-continue")]
        public ActionResult Edit(UserInfo model, bool continueEditing)
        {


            var data = _userInfoService.GetById(model.UserId);
            if (data == null)
                //No email found with the specified id
                return RedirectToAction("List");

             //  [RegularExpression("[A-Za-z0-9]*", ErrorMessage = "Username must be alphanumeric text and must not contain any special characters")]


            const string pattern = "^[a-zA-Z0-9]+$";
            var regex = new Regex(pattern);
            if (model.UserName.Length < 3)
            {
                ModelState.AddModelError("UserName", "Username must be at least 3 characters long");
            }
            if (model.UserName.Length > 30)
            {
                ModelState.AddModelError("UserName", "Username cannot be more than 30 characters long");
            }


            if (!regex.IsMatch(model.UserName))
            {
                ModelState.AddModelError("UserName", "Username must be alphanumeric text and must not contain any space or special characters");
            }
            if (string.IsNullOrEmpty(model.FirstName))
            {
                ModelState.AddModelError("FirstName", "FirstName is required");
                
            }
            if (string.IsNullOrEmpty(model.LastName))
            {
                ModelState.AddModelError("LastName", "LastName is required");

            }
            if (!CommonHelper.IsValidEmail(model.UserEmail))
            {
                ModelState.AddModelError("UserEmail", "Invalid UserEmail");
            }

            var iserror = false;
            if (data.UserName != model.UserName)
            {
                var newusername = _userInfoService.GetUserByName(model.UserName);
                if (newusername != null)
                {
                    iserror = true;
                    ModelState.AddModelError("UserName", "User Name is already taken");

                }

            }
            if (data.UserEmail != model.UserEmail)
            {
                var newusername = _userInfoService.GetUserByEmail(model.UserEmail);
                if (newusername != null)
                {
                    iserror = true;
                    ModelState.AddModelError("UserEmail", "Email is already taken");

                }

            }
            if (iserror)
                return View(model);

            if (ModelState.IsValid)
            {
                data.UserName = model.UserName;
                data.UserEmail = model.UserEmail;
                data.EmailVerified = model.EmailVerified;
                data.UserStatus = model.UserStatus;
                data.FirstName = model.FirstName;
                data.LastName = model.LastName;
                data.UpdatedDate = DateTime.UtcNow;
                data.ReferenceFrom = model.ReferenceFrom;
                data.PreventLogin = model.PreventLogin;
                data.PreventLoginNote = model.PreventLoginNote;
                // data.RegisterDate = model.RegisterDate;

                _userInfoService.Update(data);
                _unitOfWork.SaveChanges();


                if (model.EmailVerified)
                {

                    //Check if any accepted invitations exist and assign user to Organization
                    var invitations =
                        _orgInvitationService.Query(x => x.InviteeEmail == data.UserEmail && x.InviteStatus == "A")
                            .Select()
                            .ToList();
                    foreach (var invitation in invitations)
                    {
                        var modelinput = new OrgInvitationUpdateModel();
                        modelinput.InvitationGuid = invitation.InvitationGuid;
                        _organizationInfoService.UpdateOrgInvitation(ref modelinput);
                    }
                }


                return continueEditing ? RedirectToAction("Edit", new { id = model.Id }) : RedirectToAction("List");
            }
            return View(model);
        }

        [HttpGet]
        public ActionResult GenerateOneTimePass(int id)
        {
            var data = _userInfoService.GetById(id);
            if (data == null)
                //No email found with the specified id
                return RedirectToAction("List");

            data.OneTimePass = Guid.NewGuid();
            _userInfoService.Update(data);
            _unitOfWork.SaveChangesAsync();
            var url = WebConfigurationManager.AppSettings["WebURL"] + "/privatelogin?userid=" + data.UserName + "&onetimepass=" + data.OneTimePass;
            return Redirect(url);
            // return RedirectToAction("List");
        }

        [HttpPost]
        public ActionResult Delete(int id)
        {


            var data = _userInfoService.GetById(id);
            if (data == null)
                //No email found with the specified id
                return RedirectToAction("List");

            data.DeletedDate = DateTime.UtcNow;
            _userInfoService.Update(data);
            _unitOfWork.SaveChangesAsync();
            return RedirectToAction("List");
        }

        [HttpPost]
        public ActionResult DeleteSelected(ICollection<int> selectedIds)
        {
            if (selectedIds != null)
            {
                var data = _userInfoService.GetUsersByIds(selectedIds.ToArray());
                foreach (var item in data)
                {
                    item.DeletedDate = DateTime.UtcNow;
                    _userInfoService.Update(item);
                }
                _unitOfWork.SaveChangesAsync();
            }

            return Json(new { Result = true });
        }

        [HttpPost, ActionName("List")]
        [FormValueRequired("delete-all")]
        public ActionResult DeleteAll()
        {
            //_queuedEmailService.DeleteAllEmails();
            //_unitOfWork.SaveChangesAsync();
            return RedirectToAction("List");
        }
    }
}