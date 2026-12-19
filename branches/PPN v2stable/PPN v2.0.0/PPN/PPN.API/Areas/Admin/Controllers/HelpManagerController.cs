using System.IO;
using System.Linq;
using System.Web;
using PPN.Service.Help;
using System.Web.Mvc;
using PPN.Entities.Models.Help;
using Repository.Pattern.UnitOfWork;
using PPN.API.Helper;
using PPN.API.Models.Kendoui;
using System;

namespace PPN.API.Areas.Admin.Controllers
{
    [Authorize(Users = "Admin")]
    public class HelpManagerController : Controller
    {
        // GET: Admin/Help

        private readonly IHelpService _helpService;
        private readonly IUnitOfWorkAsync _unitOfWork;
        private readonly IPPNPressRelease _pPNPressRelease;

        public HelpManagerController(HelpService helpService, IUnitOfWorkAsync unitOfWorkAsync, IPPNPressRelease pPNPressRelease)
        {
            _helpService = helpService;
            _unitOfWork = unitOfWorkAsync;
            _pPNPressRelease = pPNPressRelease;
        }

        #region Help
        public ActionResult Index()
        {
            return RedirectToAction("List");
        }

        public ActionResult List(int? page)
        {
            var data = _helpService.Query().Select().ToList();
            return View(data);
        }

        public ActionResult Create()
        {
            var data = new HelpContent();
            data.IsActive = true;
            return View(data);
        }
        [HttpPost]
        [ValidateInput(false)]
        public ActionResult Create(HelpContent help, HttpPostedFileBase file)
        {
            if (ModelState.IsValid)
            {

                if (file != null && file.ContentLength > 0)
                {
                    // extract only the fielname
                    var fileName = Path.GetFileName(file.FileName);
                    var path = Path.Combine(Server.MapPath("~/Content/Uploads"), fileName);
                    file.SaveAs(path);
                    help.FileUrl = "/Content/Uploads/" + file.FileName;
                }

                _helpService.Insert(help);
                _unitOfWork.SaveChanges();

                return RedirectToAction("List");
            }
            return View(help);
        }
        public ActionResult Edit(int id)
        {
            var data = _helpService.Queryable().FirstOrDefault(x => x.Id == id);
            if (data == null)
                return RedirectToAction("List");
            return View(data);
        }
        [HttpPost]
        [ValidateInput(false)]
        public ActionResult Edit(HelpContent help, HttpPostedFileBase file)
        {
            if (ModelState.IsValid)
            {
                if (file != null && file.ContentLength > 0)
                {
                    // extract only the fielname
                    var fileName = Path.GetFileName(file.FileName);
                    var path = Path.Combine(Server.MapPath("~/Content/Uploads"), fileName);
                    file.SaveAs(path);
                    help.FileUrl = "/Content/Uploads/" + file.FileName;
                }

                _helpService.Update(help);
                _unitOfWork.SaveChanges();

                return RedirectToAction("List");
            }
            return View(help);
        }
        public ActionResult Delete(int id)
        {
            var data = _helpService.Queryable().FirstOrDefault(x => x.Id == id);
            if (data != null)
            {
                _helpService.Delete(data);
                _unitOfWork.SaveChanges();
            }
            return RedirectToAction("List");
            // return View(data);
        }
        #endregion
        #region PPNPressRelease


        public ActionResult PressReleaseList()
        {
            return View();
        }
        [HttpPost]
        public ActionResult PressReleaseListPaging(DataSourceRequest command)
        {

            var input = new PPNPressRelease_GetInput();
            input.PageNumber = command.Page;
            input.PageSize = 50;
            input.RequestingUserId = CommonHelper.ReqUserId();
            input.SearchText = "";
            var data = _pPNPressRelease.Get(input);
            var gridModel = new DataSourceResult
            {
                Data = data.PressRelease,
                Total = data.Pagination.TotalRecords
            };
            return new JsonResult
            {
                Data = gridModel
            };
        }
        public ActionResult PressReleaseEdit(int? id)
        {
            if (id.HasValue &&id>0)
            {
                var input = new PPNPressRelease_GetInput
                {
                    ShowAll = 1,
                    PPNPressReleaseId = id??0,
                    SearchText=""
                };
                var data = _pPNPressRelease.Get(input);
                if (data == null || data.PressRelease == null || data.PressRelease.Count() == 0)
                    return RedirectToAction("PressReleaseList");
                return View(data.PressRelease.FirstOrDefault());
            }
            return View(new PPNPressReleaseModel {PressReleaseDate=DateTime.Now });
        }
        [HttpPost]
        [ValidateInput(false)]
        public ActionResult PressReleaseEdit(PPNPressReleaseModel model)
        {
            if (ModelState.IsValid)
            {
                var input = new PPNPressRelease_UpdateInput
                {
                    ActionType = model.PPNPressReleaseId>0? "UPDATE" : "ADD",
                    PPNPressReleaseId = model.PPNPressReleaseId,
                    RequestingUserId = CommonHelper.ReqUserId(),
                    PressReleaseTitle=model.PressReleaseTitle,
                    PressReleaseBody= HttpUtility.HtmlDecode(model.PressReleaseBody),
                    PressReleaseDate=model.PressReleaseDate
                  
                };

                _pPNPressRelease.Update(ref input);
                if(input.MsgType=="OK")
                return RedirectToAction("PressReleaseList");
                ModelState.AddModelError("", input.MsgText);
                return View(model);
            }
            return View(model);
        }
        public ActionResult PressReleaseDelete(int id)
        {
            var getinput = new PPNPressRelease_GetInput
            {
                ShowAll = 1,
                PPNPressReleaseId = id,
                RequestingUserId=CommonHelper.ReqUserId(),
                SearchText=""
            };
            var data = _pPNPressRelease.Get(getinput);
            if (data == null || data.PressRelease == null || data.PressRelease.Count() == 0)
                return RedirectToAction("PressReleaseList");
            var input = new PPNPressRelease_UpdateInput
            {
                ActionType = "DELETE",
                PPNPressReleaseId = id,
                RequestingUserId = CommonHelper.ReqUserId()
            };
            _pPNPressRelease.Update(ref input);
            return RedirectToAction("PressReleaseList");
        }

        #endregion
    }
}