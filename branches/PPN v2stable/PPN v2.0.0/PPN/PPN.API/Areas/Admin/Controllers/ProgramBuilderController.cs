using PPN.API.Models.Kendoui;
using PPN.Entities.Models.ProgramBuilder;
using PPN.Entities.Models.Sports;
using PPN.Entities.Models.Measurement;
using PPN.Service.Lookups;
using PPN.Service.ProgramBuilder;
using Repository.Pattern.UnitOfWork;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web.Mvc;
using PPN.Entities.StoredProcedures.Models;
using PPN.Service.Sports;

namespace PPN.API.Areas.Admin.Controllers
{
    [Authorize(Users = "admin")]
    public class ProgramBuilderController : Controller
    {

        private readonly IUnitOfWorkAsync _unitOfWorkAsync;
        private readonly IActivityGroupService _activityGroupService;
        private readonly ISportsTypeService _sportsTypeService;
        private readonly IPbTemplateCategoryService _pbTemplateCategoryService;
        private readonly IPbActivityTypeService _pbActivityTypeService;
        private readonly IPbActivityCategoryService _pbActivityCategoryService;
        private readonly IPbSkillLevelService _pbSkillLevelService;
        private readonly IPbActivityTypeCategoryService _pbActivityTypeCategoryService;
        private readonly IPbActivityService _pbActivityService;
        private readonly IMeasurementUnitService _measurementUnitService;
        private readonly IMeasurementTypeService _measurementTypeService;
        public ProgramBuilderController(IUnitOfWorkAsync unitOfWorkAsync, IActivityGroupService activityGroupService,
            ISportsTypeService sportsTypeService, IPbTemplateCategoryService pbTemplateCategoryService, IPbActivityTypeService pbActivityTypeService,
            IPbActivityCategoryService pbActivityCategoryService, IPbSkillLevelService pbSkillLevelService, IPbActivityTypeCategoryService pbActivityTypeCategoryService,
            IPbActivityService pbActivityService, IMeasurementUnitService measurementUnitService, IMeasurementTypeService measurementTypeService
            )
        {
            _unitOfWorkAsync = unitOfWorkAsync;
            _activityGroupService = activityGroupService;
            _sportsTypeService = sportsTypeService;
            _pbTemplateCategoryService = pbTemplateCategoryService;
            _pbActivityTypeService = pbActivityTypeService;
            _pbActivityCategoryService = pbActivityCategoryService;
            _pbSkillLevelService = pbSkillLevelService;
            _pbActivityTypeCategoryService = pbActivityTypeCategoryService;
            _pbActivityService = pbActivityService;
            _measurementUnitService = measurementUnitService;
            _measurementTypeService = measurementTypeService;
        }

        #region ActivityGroup

        public ActionResult Index()
        {
            return RedirectToAction("ActivityGroupList");
        }


        public ActionResult ActivityGroupList()
        {
            var model = new ActivityGroup();

            return View(model);
        }


        [HttpPost]
        public ActionResult ActivityGroupListPaging(DataSourceRequest command)
        {
            var queuedEmails = _activityGroupService.ActivityGroupWithPaging(command.Page - 1, command.PageSize);
            var gridModel = new DataSourceResult
                {
                    Data = queuedEmails,
                    Total = queuedEmails.TotalCount
                };
            return new JsonResult
            {
                Data = gridModel
            };
        }





        public ActionResult AddActivityGroup()
        {

            IEnumerable<SportsType> sportsTypes = _sportsTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();
            IEnumerable<PBTemplateCategory> pbTemplateCategories = _pbTemplateCategoryService.Queryable().Where(x => x.DeletedDate == null).ToList();
            ViewBag.SportsId = new SelectList(sportsTypes, "SportsId", "SportsName");
            ViewBag.PBTemplateCategoryId = new SelectList(pbTemplateCategories, "PBTemplateCategoryId", "PBTemplateCategoryName");
            var data = new ActivityGroup();
            return View(data);
        }


        [HttpPost]
        public ActionResult AddActivityGroup(ActivityGroup model)
        {

            IEnumerable<SportsType> sportsTypes = _sportsTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();
            IEnumerable<PBTemplateCategory> pbTemplateCategories = _pbTemplateCategoryService.Queryable().Where(x => x.DeletedDate == null).ToList();
            ViewBag.SportsId = new SelectList(sportsTypes, "SportsId", "SportsName", model.SportsId);
            ViewBag.PBTemplateCategoryId = new SelectList(pbTemplateCategories, "PBTemplateCategoryId", "PBTemplateCategoryName", model.PBTemplateCategoryId);

            model.CreatedDate = DateTime.UtcNow;

            if (ModelState.IsValid)
            {
                _activityGroupService.Insert(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("ActivityGroupList");
            }

            return View(model);
        }

        public ActionResult EditActivityGroup(int id = 0)
        {
            IEnumerable<SportsType> sportsTypes = _sportsTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();
            IEnumerable<PBTemplateCategory> pbTemplateCategories = _pbTemplateCategoryService.Queryable().Where(x => x.DeletedDate == null).ToList();

            var data = _activityGroupService.Find(id);
            if (data == null)
                return RedirectToAction("ActivityGroupList");

            ViewBag.SportsId = new SelectList(sportsTypes, "SportsId", "SportsName", data.SportsId);
            ViewBag.PBTemplateCategoryId = new SelectList(pbTemplateCategories, "PBTemplateCategoryId", "PBTemplateCategoryName", data.PBTemplateCategoryId);

            return View(data);
        }

        [HttpPost]
        public ActionResult EditActivityGroup(ActivityGroup model)
        {
            IEnumerable<SportsType> sportsTypes = _sportsTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();
            IEnumerable<PBTemplateCategory> pbTemplateCategories = _pbTemplateCategoryService.Queryable().Where(x => x.DeletedDate == null).ToList();


            if (ModelState.IsValid)
            {
                _activityGroupService.Update(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("ActivityGroupList");
            }

            ViewBag.SportsId = new SelectList(sportsTypes, "SportsId", "SportsName", model.SportsId);
            ViewBag.PBTemplateCategoryId = new SelectList(pbTemplateCategories, "PBTemplateCategoryId", "PBTemplateCategoryName", model.PBTemplateCategoryId);

            return View(model);
        }

        public ActionResult DeleteActivityGroup(int id)
        {
            var data = _activityGroupService.Find(id);

            if (data == null)
                return RedirectToAction("ActivityGroupList");
            try
            {
                data.DeletedDate = DateTime.UtcNow;

                _activityGroupService.Update(data);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("ActivityGroupList");
            }
            catch (Exception ex)
            {

                return RedirectToAction("ActivityGroupList");
                //ModelState.AddModelError("", "Account in use. Can't delete");
            }
            return View(data);
        }


        #endregion

        #region PbTemplateCategory

        public ActionResult PbTemplateCategoryList()
        {
            var data = _pbTemplateCategoryService.Queryable().Where(x => x.DeletedDate == null).ToList();
            return View(data);
        }

        public ActionResult AddPbTemplateCategory()
        {

            var data = new PBTemplateCategory();
            return View(data);
        }


        [HttpPost]
        public ActionResult AddPbTemplateCategory(PBTemplateCategory model)
        {
            model.CreatedDate = DateTime.UtcNow;

            if (ModelState.IsValid)
            {
                _pbTemplateCategoryService.Insert(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("PbTemplateCategoryList");
            }

            return View(model);
        }

        public ActionResult EditPbTemplateCategory(int id = 0)
        {

            var data = _pbTemplateCategoryService.Find(id);
            if (data == null)
                return RedirectToAction("PbTemplateCategoryList");

            return View(data);
        }

        [HttpPost]
        public ActionResult EditPbTemplateCategory(PBTemplateCategory model)
        {
            model.UpdatedDate = DateTime.UtcNow;

            if (ModelState.IsValid)
            {
                _pbTemplateCategoryService.Update(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("PbTemplateCategoryList");
            }


            return View(model);
        }

        public ActionResult DeletePbTemplateCategory(int id)
        {
            var data = _pbTemplateCategoryService.Find(id);

            if (data == null)
                return RedirectToAction("PbTemplateCategoryList");
            try
            {
                data.DeletedDate = DateTime.UtcNow;
                _pbTemplateCategoryService.Update(data);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("PbTemplateCategoryList");
            }
            catch (Exception ex)
            {

                return RedirectToAction("PbTemplateCategoryList");
                //ModelState.AddModelError("", "Account in use. Can't delete");
            }
            return View(data);
        }

        #endregion

        #region ActivityType
        public ActionResult ActivityTypeList()
        {
            var data = _pbActivityTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();
            return View(data);
        }

        public ActionResult AddActivityType()
        {

            var data = new PBActivityType();
            return View(data);
        }


        [HttpPost]
        public ActionResult AddActivityType(PBActivityType model)
        {


            model.CreatedDate = DateTime.UtcNow;

            if (ModelState.IsValid)
            {
                _pbActivityTypeService.Insert(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("ActivityTypeList");
            }

            return View(model);
        }

        public ActionResult EditActivityType(int id = 0)
        {
            var data = _pbActivityTypeService.Find(id);
            if (data == null)
                return RedirectToAction("ActivityTypeList");

            return View(data);
        }

        [HttpPost]
        public ActionResult EditActivityType(PBActivityType model)
        {
            model.UpdatedDate = DateTime.UtcNow;
            if (ModelState.IsValid)
            {
                _pbActivityTypeService.Update(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("ActivityTypeList");
            }

            return View(model);
        }

        public ActionResult DeleteActivityType(int id)
        {
            var data = _pbActivityTypeService.Find(id);

            if (data == null)
                return RedirectToAction("ActivityTypeList");
            try
            {
                data.DeletedDate = DateTime.UtcNow;
                _pbActivityTypeService.Update(data);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("ActivityTypeList");
            }
            catch (Exception ex)
            {

                return RedirectToAction("ActivityTypeList");
                //ModelState.AddModelError("", "Account in use. Can't delete");
            }
            return View(data);
        }


        #endregion


        #region PbActivityCategory

        public ActionResult ActivityCategoryList(int? sportsId, int? PBActivityTypeid, string searchText)
        {
            IEnumerable<SportsType> sportsTypes = _sportsTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();
            IEnumerable<PBActivityType> pbActivityTypes = _pbActivityTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();
            ViewBag.SportsId = new SelectList(sportsTypes, "SportsId", "SportsName", sportsId);
            ViewBag.PBActivityTypeId = new SelectList(pbActivityTypes, "PBActivityTypeId", "ActivityTypeName", PBActivityTypeid);
            var data = _pbActivityCategoryService.Query().Include(x => x.SportsType).Include(x => x.ActivityType).Select().Where(x => x.DeletedDate == null).ToList();

            //to filter the data depending on the sportsId and activitytypeid
            if (sportsId != null && sportsId > 0 && PBActivityTypeid != null && PBActivityTypeid > 0)
                data = data.Where(x => x.SportsId == sportsId && x.PBActivityTypeId == PBActivityTypeid).ToList();
            else if (sportsId != null && sportsId > 0 && PBActivityTypeid == null)
                data = data.Where(x => x.SportsId == sportsId).ToList();
            else if (sportsId == null && PBActivityTypeid != null && PBActivityTypeid > 0)
                data = data.Where(x => x.PBActivityTypeId == PBActivityTypeid).ToList();
            //to filter the data depending on the activitycategoryname and comparing all by converting both the text and searchtext to uppercase
            data = !string.IsNullOrEmpty(searchText) ? data.Where(x => x.ActivityCategoryName.ToUpper().Contains(searchText.ToUpper())).ToList() : data;
            return View(data);
        }

        public ActionResult AddActivityCategory()
        {

            IEnumerable<SportsType> sportsTypes = _sportsTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();
            IEnumerable<PBActivityType> pbActivityTypes = _pbActivityTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();
            ViewBag.SportsId = new SelectList(sportsTypes, "SportsId", "SportsName");
            ViewBag.PBActivityTypeId = new SelectList(pbActivityTypes, "PBActivityTypeId", "ActivityTypeName");
            var data = new PBActivityCategory();
            return View(data);
        }


        [HttpPost]
        public ActionResult AddActivityCategory(PBActivityCategory model)
        {

            IEnumerable<SportsType> sportsTypes = _sportsTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();
            IEnumerable<PBActivityType> pbActivityTypes = _pbActivityTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();
            ViewBag.SportsId = new SelectList(sportsTypes, "SportsId", "SportsName", model.SportsId);
            ViewBag.PBActivityTypeId = new SelectList(pbActivityTypes, "PBActivityTypeId", "ActivityTypeName", model.PBActivityTypeId);

            model.CreatedDate = DateTime.UtcNow;
            //duplicate data check
            var duplicateData = _pbActivityCategoryService.Query().Select()
                .Where(x => x.ActivityCategoryName == model.ActivityCategoryName && x.PBActivityTypeId == model.PBActivityTypeId
                    && x.SportsId == model.SportsId && x.LookupName == model.LookupName && x.IsActive == model.IsActive && x.DeletedDate == null);

            if (duplicateData.Any())
            {
                ViewBag.AlertMessage = "Duplicate Record Cannot be Added";
                return View("AddActivityCategory", model);
            }
            if (ModelState.IsValid)
            {
                _pbActivityCategoryService.Insert(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("ActivityCategoryList");
            }

            return View(model);
        }

        public ActionResult EditActivityCategory(int id = 0)
        {
            IEnumerable<SportsType> sportsTypes = _sportsTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();
            IEnumerable<PBActivityType> pbActivityTypes = _pbActivityTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();
            var data = _pbActivityCategoryService.Find(id);
            if (data == null)
                return RedirectToAction("ActivityCategoryList");
            ViewBag.SportsId = new SelectList(sportsTypes, "SportsId", "SportsName", data.SportsId);
            ViewBag.PBActivityTypeId = new SelectList(pbActivityTypes, "PBActivityTypeId", "ActivityTypeName", data.PBActivityTypeId);
            return View(data);
        }

        [HttpPost]
        public ActionResult EditActivityCategory(PBActivityCategory model)
        {
            IEnumerable<SportsType> sportsTypes = _sportsTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();
            IEnumerable<PBActivityType> pbActivityTypes = _pbActivityTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();

            model.UpdatedDate = DateTime.UtcNow;
            var duplicateData = _pbActivityCategoryService.Queryable()
              .Where(x => x.PBActivityTypeId == model.PBActivityTypeId
                  && x.SportsId == model.SportsId
                  && x.ActivityCategoryName == model.ActivityCategoryName
                  && x.LookupName == model.LookupName
                  && x.IsActive == model.IsActive
                  && x.PBActivityCategoryId != model.PBActivityCategoryId
                  && x.DeletedDate == null).Count();

            if (duplicateData != 0)
            {
                TempData["AlertMessage"] = "Duplicate Record Cannot be Edited";
                return RedirectToAction("EditActivityCategory", model.PBActivityCategoryId);
            }
            if (ModelState.IsValid)
            {
                _pbActivityCategoryService.Update(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("ActivityCategoryList");
            }

            ViewBag.SportsId = new SelectList(sportsTypes, "SportsId", "SportsName", model.SportsId);
            ViewBag.PBActivityTypeId = new SelectList(pbActivityTypes, "PBActivityTypeId", "ActivityTypeName", model.PBActivityTypeId);

            return View(model);
        }

        public ActionResult DeleteActivityCategory(int id)
        {
            var data = _pbActivityCategoryService.Find(id);

            if (data == null)
                return RedirectToAction("ActivityCategoryList");
            try
            {
                data.DeletedDate = DateTime.UtcNow;

                _pbActivityCategoryService.Update(data);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("ActivityCategoryList");
            }
            catch (Exception ex)
            {

                return RedirectToAction("ActivityCategoryList");
                //ModelState.AddModelError("", "Account in use. Can't delete");
            }
        }

        #endregion

        #region PbSkillLevel

        public ActionResult SkillLevelList()
        {
            var data = _pbSkillLevelService.Queryable().Where(x => x.DeletedDate == null).ToList();
            return View(data);
        }

        public ActionResult AddSkillLevel()
        {

            var data = new PBSkillLevel();
            return View(data);
        }


        [HttpPost]
        public ActionResult AddSkillLevel(PBSkillLevel model)
        {
            if (ModelState.IsValid)
            {
                model.CreatedDate = DateTime.UtcNow;
                _pbSkillLevelService.Insert(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("SkillLevelList");
            }

            return View(model);
        }

        public ActionResult EditSkillLevel(int id = 0)
        {
            var data = _pbSkillLevelService.Find(id);
            if (data == null)
                return RedirectToAction("SkillLevelList");

            return View(data);
        }

        [HttpPost]
        public ActionResult EditSkillLevel(PBSkillLevel model)
        {
            model.UpdatedDate = DateTime.UtcNow;
            if (ModelState.IsValid)
            {
                _pbSkillLevelService.Update(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("SkillLevelList");
            }

            return View(model);
        }

        public ActionResult DeleteSkillLevel(int id)
        {
            var data = _pbSkillLevelService.Find(id);

            if (data == null)
                return RedirectToAction("SkillLevelList");
            try
            {
                data.DeletedDate = DateTime.UtcNow;
                _pbSkillLevelService.Update(data);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("SkillLevelList");
            }
            catch (Exception ex)
            {

                return RedirectToAction("SkillLevelList");
                //ModelState.AddModelError("", "Account in use. Can't delete");
            }
            return View(data);
        }
        #endregion

        #region PBActivityTypeCategory

        public ActionResult ActivityTypeCategoryList(int? sportsId, int? PBActivityTypeid, string searchText)
        {
            IEnumerable<SportsType> sportsTypes = _sportsTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();
            IEnumerable<PBActivityType> pbActivityTypes = _pbActivityTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();
            ViewBag.SportsId = new SelectList(sportsTypes, "SportsId", "SportsName", sportsId);
            ViewBag.PBActivityTypeId = new SelectList(pbActivityTypes, "PBActivityTypeId", "ActivityTypeName", PBActivityTypeid);
            var data = _pbActivityTypeCategoryService.Query()
                .Include(x => x.SportsType)
                .Include(x => x.PbTemplateCategory)
                .Include(x => x.PbActivityType)
                .Include(x => x.PBActivityCategory)
                .Select()
                .Where(x => x.DeletedDate == null)
                                .ToList();
            //to filter the data depending on the sportsId and activitytypeid
            if (sportsId != null && sportsId > 0 && PBActivityTypeid != null && PBActivityTypeid > 0)
                data = data.Where(x => x.SportsId == sportsId && x.PBActivityTypeId == PBActivityTypeid).ToList();
            else if (sportsId != null && sportsId > 0 && PBActivityTypeid == null)
                data = data.Where(x => x.SportsId == sportsId).ToList();
            else if (sportsId == null && PBActivityTypeid != null && PBActivityTypeid > 0)
                data = data.Where(x => x.PBActivityTypeId == PBActivityTypeid).ToList();
            //to filter the data depending on the activitycategoryname and comparing all by converting both the text and searchtext to uppercase
            data = !string.IsNullOrEmpty(searchText) ? data.Where(x => x.PBActivityCategory.ActivityCategoryName.ToUpper().Contains(searchText.ToUpper())).ToList() : data;
            return View(data);
        }


        public ActionResult AddActivityTypeCategory()
        {
            IEnumerable<PBTemplateCategory> pbTemplateCategories = _pbTemplateCategoryService.Queryable().Where(x => x.DeletedDate == null).ToList();
            //IEnumerable<PBActivityCategory> pbActivityCategories = _pbActivityCategoryService.Queryable().Where(x => x.DeletedDate == null).ToList();
            IEnumerable<SportsType> sportsTypes = _sportsTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();
            IEnumerable<PBActivityType> pbActivityTypes = _pbActivityTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();

            ViewBag.PBTemplateCategoryId = new SelectList(pbTemplateCategories, "PBTemplateCategoryId", "PBTemplateCategoryName");
            ViewBag.PBActivityCategoryId = new SelectList("PBActivityCategoryId", "ActivityCategoryName");
            ViewBag.SportsId = new SelectList(sportsTypes, "SportsId", "SportsName");
            ViewBag.PBActivityTypeId = new SelectList(pbActivityTypes, "PBActivityTypeId", "ActivityTypeName");

            var PBActivityTypeCategory = new PBActivityTypeCategory();

            return View(PBActivityTypeCategory);
        }


        [HttpPost]
        public ActionResult AddActivityTypeCategory(PBActivityTypeCategory model)
        {

            IEnumerable<PBActivityCategory> pbActivityCategories = null;
            IEnumerable<PBTemplateCategory> pbTemplateCategories = _pbTemplateCategoryService.Queryable().Where(x => x.DeletedDate == null).ToList();
            IEnumerable<SportsType> sportsTypes = _sportsTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();
            if (model.SportsId != null)
            {
                pbActivityCategories = _pbActivityCategoryService.Queryable().Where(x => x.DeletedDate == null && x.SportsId == model.SportsId).ToList();
            }
            else
            {
                pbActivityCategories = _pbActivityCategoryService.Queryable().Where(x => x.DeletedDate == null && x.PBActivityTypeId == model.PBActivityTypeId).ToList();
            }
            IEnumerable<PBActivityType> pbActivityTypes = _pbActivityTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();

            ViewBag.PBTemplateCategoryId = new SelectList(pbTemplateCategories, "PBTemplateCategoryId", "PBTemplateCategoryName", model.PBTemplateCategoryId);
            ViewBag.PBActivityCategoryId = new SelectList(pbActivityCategories, "PBActivityCategoryId", "ActivityCategoryName", model.PBActivityCategoryId);
            ViewBag.SportsId = new SelectList(sportsTypes, "SportsId", "SportsName", model.SportsId);
            ViewBag.PBActivityTypeId = new SelectList(pbActivityTypes, "PBActivityTypeId", "ActivityTypeName", model.PBActivityTypeId);

            model.CreatedDate = DateTime.UtcNow;

            //validations for duplication
            var duplicateData = _pbActivityTypeCategoryService.Query().Select()
                .Where(x => x.PBActivityCategoryId == model.PBActivityCategoryId && x.PBActivityTypeId == model.PBActivityTypeId && x.SportsId == model.SportsId && x.PBTemplateCategoryId == model.PBTemplateCategoryId && x.DeletedDate == null);

            if (duplicateData.Any())
            {
                ViewBag.AlertMessage = "Duplicate Record Cannot be Added";
                return View("AddActivityTypeCategory", model);
            }
            if (ModelState.IsValid)
            //if (ModelState.IsValid && model.PBActivityTypeCategoryId != 0)
            {
                _pbActivityTypeCategoryService.Insert(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("ActivityTypeCategoryList");
            }
            return View(model);
        }

        public ActionResult EditActivityTypeCategory(int id = 0)
        {
            IEnumerable<PBActivityCategory> pbActivityCategories = null;
            IEnumerable<PBTemplateCategory> pbTemplateCategories = _pbTemplateCategoryService.Queryable().Where(x => x.DeletedDate == null).ToList();
            IEnumerable<SportsType> sportsTypes = _sportsTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();
            IEnumerable<PBActivityType> pbActivityTypes = _pbActivityTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();

            var data = _pbActivityTypeCategoryService.Find(id);

            if (data == null)
                return RedirectToAction("ActivityTypeCategoryList");

            if (data.SportsId != null)
            {
                pbActivityCategories = _pbActivityCategoryService.Queryable().Where(x => x.DeletedDate == null && x.SportsId == data.SportsId).ToList();
            }
            else
            {
                pbActivityCategories = _pbActivityCategoryService.Queryable().Where(x => x.DeletedDate == null && x.PBActivityTypeId == data.PBActivityTypeId).ToList();
            }

            ViewBag.PBTemplateCategoryId = new SelectList(pbTemplateCategories, "PBTemplateCategoryId", "PBTemplateCategoryName", data.PBTemplateCategoryId);
            ViewBag.PBActivityCategoryId = new SelectList(pbActivityCategories, "PBActivityCategoryId", "ActivityCategoryName", data.PBActivityCategoryId);
            ViewBag.SportsId = new SelectList(sportsTypes, "SportsId", "SportsName", data.SportsId);
            ViewBag.PBActivityTypeId = new SelectList(pbActivityTypes, "PBActivityTypeId", "ActivityTypeName", data.PBActivityTypeId);

            return View(data);
        }

        [HttpPost]
        public ActionResult EditActivityTypeCategory(PBActivityTypeCategory model)
        {
            IEnumerable<PBTemplateCategory> pbTemplateCategories = _pbTemplateCategoryService.Queryable().Where(x => x.DeletedDate == null).ToList();
            IEnumerable<PBActivityCategory> pbActivityCategories = _pbActivityCategoryService.Queryable().Where(x => x.DeletedDate == null).ToList();
            IEnumerable<SportsType> sportsTypes = _sportsTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();
            IEnumerable<PBActivityType> pbActivityTypes = _pbActivityTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();

            model.UpdatedDate = DateTime.UtcNow;

            var duplicateData = _pbActivityTypeCategoryService.Queryable()
               .Where(x => x.PBActivityCategoryId == model.PBActivityCategoryId
                   && x.PBActivityTypeId == model.PBActivityTypeId
                   && x.SportsId == model.SportsId
                   && x.PBTemplateCategoryId == model.PBTemplateCategoryId
                   && x.PBActivityTypeCategoryId != model.PBActivityTypeCategoryId
                   && x.DeletedDate == null).Count();

            if (duplicateData != 0)
            {
                TempData["AlertMessage"] = "Duplicate Record Cannot be Edited";
                return RedirectToAction("EditActivityTypeCategory", model.PBActivityTypeCategoryId);
            }

            if (model.SportsId != null)
            {
                pbActivityCategories = _pbActivityCategoryService.Queryable().Where(x => x.DeletedDate == null && x.SportsId == model.SportsId).ToList();
            }
            else
            {
                pbActivityCategories = _pbActivityCategoryService.Queryable().Where(x => x.DeletedDate == null && x.PBActivityTypeId == model.PBActivityTypeId).ToList();
            }

            if (ModelState.IsValid && pbActivityCategories.Count() != 0)
            {
                _pbActivityTypeCategoryService.Update(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("ActivityTypeCategoryList");
            }


            ViewBag.PBTemplateCategoryId = new SelectList(pbTemplateCategories, "PBTemplateCategoryId", "PBTemplateCategoryName", model.PBTemplateCategoryId);
            ViewBag.PBActivityCategoryId = new SelectList(pbActivityCategories, "PBActivityCategoryId", "ActivityCategoryName", model.PBActivityCategoryId);
            ViewBag.SportsId = new SelectList(sportsTypes, "SportsId", "SportsName", model.SportsId);
            ViewBag.PBActivityTypeId = new SelectList(pbActivityTypes, "PBActivityTypeId", "ActivityTypeName", model.PBActivityTypeId);

            return View(model);
        }

        public ActionResult DeleteActivityTypeCategory(int id)
        {
            var data = _pbActivityTypeCategoryService.Find(id);

            if (data == null)
                return RedirectToAction("ActivityTypeCategoryList");
            try
            {
                data.DeletedDate = DateTime.UtcNow;

                _pbActivityTypeCategoryService.Update(data);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("ActivityTypeCategoryList");
            }
            catch (Exception ex)
            {

                return RedirectToAction("ActivityTypeCategoryList");
                //ModelState.AddModelError("", "Account in use. Can't delete");
            }
            return View(data);
        }


        public JsonResult GetPBActivityCategory(PBActivityCategoryTypeInput model)
        {
            IEnumerable<PBActivityCategory> pbActivityCategories;
            var query = _pbActivityCategoryService.Queryable();
            if (model.SportId != null && model.SportId > 0)
                query = query.Where(x => x.SportsId == model.SportId || x.SportsId == null);
            query = query.Where(x => x.PBActivityTypeId == model.PBActivityTypeId);
            pbActivityCategories = query.ToList();
            //if (model.SportId != null)
            //{
            //    pbActivityCategories = _pbActivityCategoryService.Queryable().Where(x => x.DeletedDate == null && x.SportsId == model.SportId).ToList();
            //}
            //else
            //{
            //    pbActivityCategories = _pbActivityCategoryService.Queryable().Where(x => x.DeletedDate == null && x.PBActivityTypeId == model.PBActivityTypeId).ToList();
            //}
            return Json(pbActivityCategories, JsonRequestBehavior.AllowGet);
        }
        #endregion

        #region PBActivitySystemType
        public ActionResult PBActivitySystemTypeList()
        {
            IEnumerable<PBActivity> data = _pbActivityService.Query(x => x.DeletedDate == null && x.SecurityType == "sy")
                .Include(x => x.PbActivityType)
                .Include(x => x.PBActivityCategory)
                .Include(x => x.pbTemplateCategory)
                //.Include(x => x.PBMeasurementType)
                //.Include(x => x.PBMeasurementUnit)
                .Select().ToList();
            IEnumerable<MeasurementUnit> measurementUnits = _measurementUnitService.Queryable().Where(x => x.DeletedDate == null).ToList();
            IEnumerable<MeasurementType> measurementType = _measurementTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();
            List<PBActivityFinal> PBActivityFinals = new List<PBActivityFinal>();
            foreach (var item in data)
            {
                PBActivityFinal pbactivityfinal = new PBActivityFinal();
                pbactivityfinal.PBActivityId = item.PBActivityId;
                pbactivityfinal.ActivityName = item.ActivityName;
                pbactivityfinal.SecurityType = item.SecurityType;
                pbactivityfinal.PBTemplateCategoryName = item.pbTemplateCategory.PBTemplateCategoryName;
                pbactivityfinal.PBactivityTypeName = item.PbActivityType.ActivityTypeName;
                pbactivityfinal.PBActivityCategoryName = item.PBActivityCategory.ActivityCategoryName;
                pbactivityfinal.IsPublished = item.IsPublished;
                pbactivityfinal.IsActive = item.IsActive;
                pbactivityfinal.UseSet = item.UseSet;
                pbactivityfinal.UseinKPM = item.UseinKPM;
                pbactivityfinal.IsLowestBest1 = item.IsLowestBest1;
                pbactivityfinal.IsLowestBest2 = item.IsLowestBest2;
                pbactivityfinal.IsLowestBest3 = item.IsLowestBest3;
                pbactivityfinal.TotalSets = item.TotalSets;
                pbactivityfinal.TotalReps = item.TotalReps;
                foreach (var itemMeasurement in measurementType)
                {
                    if (itemMeasurement.TypeId == item.MeasurementTypeId)
                        pbactivityfinal.MeasurementType = itemMeasurement.MeasurementName;
                    else if (itemMeasurement.TypeId == item.MeasurementTypeId2)
                    {
                        pbactivityfinal.MeasurementType2 = itemMeasurement.MeasurementName;
                    }
                    else if (itemMeasurement.TypeId == item.MeasurementTypeId3)
                    {
                        pbactivityfinal.MeasurementType3 = itemMeasurement.MeasurementName;
                    }
                }

                foreach (var itemMeasurementUnit in measurementUnits)
                {
                    if (itemMeasurementUnit.MeasurementId == item.MeasurementUnitId)
                        pbactivityfinal.MeasurementUnit = itemMeasurementUnit.UnitName;
                    else if (itemMeasurementUnit.MeasurementId == item.MeasurementUnitId)
                    {
                        pbactivityfinal.MeasurementUnit2 = itemMeasurementUnit.UnitName;
                    }
                    else if (itemMeasurementUnit.MeasurementId == item.MeasurementUnitId)
                    {
                        pbactivityfinal.MeasurementUnit3 = itemMeasurementUnit.UnitName;
                    }
                }
                PBActivityFinals.Add(pbactivityfinal);
            }
            //var data = _pbActivityService.Query(x => x.DeletedDate == null && x.SecurityType=="sy").Select().ToList();
            return View(PBActivityFinals);
        }

        public ActionResult AddPBactivitySystemType()
        {
            IEnumerable<MeasurementUnit> measurementUnits = _measurementUnitService.Queryable().Where(x => x.DeletedDate == null).ToList();
            IEnumerable<MeasurementType> measurementType = _measurementTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();
            //IEnumerable<PBActivityType> pbActivityTypes = _pbActivityTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();
            //IEnumerable<PBActivityCategory> pbActivityCategories = _pbActivityCategoryService.Queryable().Where(x => x.DeletedDate == null).ToList();
            IEnumerable<PBTemplateCategory> pbTemplateCategories = _pbTemplateCategoryService.Queryable().Where(x => x.DeletedDate == null).ToList();
            IEnumerable<SportsType> sportsTypes = _sportsTypeService.Queryable().Where(x => x.DeletedDate == null && x.IsActive == true).ToList();

            ViewBag.measurementUnitIds = new SelectList(measurementUnits, "MeasurementId", "UnitName");
            ViewBag.measurementTypeIds = new SelectList(measurementType, "TypeId", "MeasurementName");
            ViewBag.measurementUnitIds2 = new SelectList(measurementUnits, "MeasurementId", "UnitName");
            ViewBag.measurementTypeIds2 = new SelectList(measurementType, "TypeId", "MeasurementName");
            ViewBag.measurementUnitIds3 = new SelectList(measurementUnits, "MeasurementId", "UnitName");
            ViewBag.measurementTypeIds3 = new SelectList(measurementType, "TypeId", "MeasurementName");
            ViewBag.PBActivityTypeId = new SelectList("PBActivityTypeId", "ActivityTypeName");
            ViewBag.PBActivityCategoryId = new SelectList("PBActivityCategoryId", "ActivityCategoryName");
            ViewBag.PBTemplateCategoryId = new SelectList(pbTemplateCategories, "PBTemplateCategoryId", "PBTemplateCategoryName");
            ViewBag.SportsId = new SelectList(sportsTypes, "SportsId", "SportsName");
            var pbActivity = new PBActivity();
            return View(pbActivity);
        }

        [HttpPost]
        public ActionResult AddPBactivitySystemType(PBActivity model)
        {
            IEnumerable<MeasurementUnit> measurementUnits = _measurementUnitService.Queryable().Where(x => x.DeletedDate == null).ToList();
            IEnumerable<MeasurementType> measurementType = _measurementTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();
            IEnumerable<PBActivityType> pbActivityTypes = _pbActivityTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();
            IEnumerable<PBActivityCategory> pbActivityCategories = _pbActivityCategoryService.Queryable().Where(x => x.DeletedDate == null).ToList();
            IEnumerable<PBTemplateCategory> pbTemplateCategories = _pbTemplateCategoryService.Queryable().Where(x => x.DeletedDate == null).ToList();
            IEnumerable<SportsType> sportsTypes = _sportsTypeService.Queryable().Where(x => x.DeletedDate == null && x.IsActive == true).ToList();


            ViewBag.measurementUnitIds = new SelectList(measurementUnits, "MeasurementId", "UnitName", model.MeasurementUnitId);
            ViewBag.measurementTypeIds = new SelectList(measurementType, "TypeId", "MeasurementName", model.MeasurementTypeId);
            ViewBag.measurementUnitIds2 = new SelectList(measurementUnits, "MeasurementId", "UnitName", model.MeasurementUnitId2);
            ViewBag.measurementTypeIds2 = new SelectList(measurementType, "TypeId", "MeasurementName", model.MeasurementTypeId2);
            ViewBag.measurementUnitIds3 = new SelectList(measurementUnits, "MeasurementId", "UnitName", model.MeasurementUnitId3);
            ViewBag.measurementTypeIds3 = new SelectList(measurementType, "TypeId", "MeasurementName", model.MeasurementTypeId3);
            ViewBag.PBActivityTypeId = new SelectList(pbActivityTypes, "PBActivityTypeId", "ActivityTypeName", model.PBActivityTypeId);
            ViewBag.PBActivityCategoryId = new SelectList(pbActivityCategories, "PBActivityCategoryId", "ActivityCategoryName", model.PBActivityCategoryId);
            ViewBag.PBTemplateCategoryId = new SelectList(pbTemplateCategories, "PBTemplateCategoryId", "PBTemplateCategoryName", model.PBTemplateCategoryId);
            ViewBag.SportsId = new SelectList(sportsTypes, "SportsId", "SportsName");
            model.SecurityType = "SY";
            model.CreatedDate = DateTime.UtcNow;

            //validations for duplication
            if (model.PBActivityTypeId != 0 && model.PBTemplateCategoryId != 0 && model.PBActivityCategoryId != 0)
            {
                var duplicateData = _pbActivityService.Query().Select()
                    .Where(x => x.ActivityName == model.ActivityName
                        && x.PBTemplateCategoryId == model.PBTemplateCategoryId
                        && x.PBActivityTypeId == model.PBActivityTypeId
                        && x.PBActivityCategoryId == model.PBActivityCategoryId
                        && x.SecurityType == model.SecurityType
                        && x.MeasurementTypeId == model.MeasurementTypeId
                        && x.MeasurementUnitId == model.MeasurementUnitId
                        && x.MeasurementTypeId2 == model.MeasurementTypeId2
                        && x.MeasurementUnitId2 == model.MeasurementUnitId2
                        && x.MeasurementTypeId3 == model.MeasurementTypeId3
                        && x.IsActive == model.IsActive
                        && x.UseinKPM == model.UseinKPM
                        && x.IsPublished == model.IsPublished
                        && x.IsLowestBest1 == model.IsLowestBest1
                        && x.IsLowestBest2 == model.IsLowestBest2
                        && x.IsLowestBest3 == model.IsLowestBest3
                        && x.UseSet == model.UseSet
                        && x.TotalSets == model.TotalSets
                        && x.TotalReps == model.TotalReps
                        && x.DeletedDate == null);

                if (duplicateData.Count() > 0)
                {
                    ViewBag.AlertMessage = "Duplicate Record Cannot be Added";
                    return View("AddPBactivitySystemType", model);
                }
            }

            if (ModelState.IsValid)
            {
                _pbActivityService.Insert(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("PBActivitySystemTypeList");
            }
            return View(model);

        }


        public ActionResult EditPBActivitySystemType(int id = 0)
        {

            IEnumerable<MeasurementUnit> measurementUnits = _measurementUnitService.Queryable().Where(x => x.DeletedDate == null).ToList();
            IEnumerable<MeasurementType> measurementTypes = _measurementTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();

            IEnumerable<PBTemplateCategory> pbTemplateCategories = _pbTemplateCategoryService.Queryable().Where(x => x.DeletedDate == null).ToList();
            IEnumerable<SportsType> sportsTypes = _sportsTypeService.Queryable().Where(x => x.DeletedDate == null && x.IsActive == true).ToList();

            var data = _pbActivityService.Find(id);
            List<MySelectModel> ActivityTypes = _pbActivityTypeService.GetActivityTypeDdl(data.PBTemplateCategoryId ?? default(int));
            IEnumerable<PBActivityCategory> tempPBActivityCategories = _pbActivityCategoryService.Queryable().Where(x => x.DeletedDate == null).ToList();
            PBActivityCategory pbActivityCategory = (PBActivityCategory)tempPBActivityCategories.Where(x => x.PBActivityCategoryId == data.PBActivityCategoryId).FirstOrDefault();
            List<MySelectModel> pbActivityCategories = _pbActivityCategoryService.GetActivityCategoryDdl(data.PBTemplateCategoryId ?? default(int), data.PBActivityTypeId, pbActivityCategory.SportsId);

            if (data == null)
                return RedirectToAction("PBActivitySystemTypeList");



            ViewBag.measurementUnitIds = new SelectList(measurementUnits, "MeasurementId", "UnitName", data.MeasurementUnitId);
            ViewBag.measurementTypeIds = new SelectList(measurementTypes, "TypeId", "MeasurementName", data.MeasurementTypeId);
            ViewBag.measurementUnitIds2 = new SelectList(measurementUnits, "MeasurementId", "UnitName", data.MeasurementUnitId2);
            ViewBag.measurementTypeIds2 = new SelectList(measurementTypes, "TypeId", "MeasurementName", data.MeasurementTypeId2);
            ViewBag.measurementUnitIds3 = new SelectList(measurementUnits, "MeasurementId", "UnitName", data.MeasurementUnitId3);
            ViewBag.measurementTypeIds3 = new SelectList(measurementTypes, "TypeId", "MeasurementName", data.MeasurementTypeId3);
            ViewBag.PBActivityTypeId = new SelectList(ActivityTypes, "Id", "Value", data.PBActivityTypeId);
            ViewBag.PBActivityCategoryId = new SelectList(pbActivityCategories, "Id", "Value", data.PBActivityCategoryId);
            ViewBag.PBTemplateCategoryId = new SelectList(pbTemplateCategories, "PBTemplateCategoryId", "PBTemplateCategoryName", data.PBTemplateCategoryId);
            ViewBag.SportsId = new SelectList(sportsTypes, "SportsId", "SportsName", pbActivityCategory.SportsId);
            return View(data);
        }

        [HttpPost]
        public ActionResult EditPBActivitySystemType(PBActivity model)
        {
            IEnumerable<PBActivityType> pbActivityTypes = _pbActivityTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();
            IEnumerable<PBActivityCategory> pbActivityCategories = _pbActivityCategoryService.Queryable().Where(x => x.DeletedDate == null).ToList();
            IEnumerable<MeasurementUnit> measurementUnits = _measurementUnitService.Queryable().Where(x => x.DeletedDate == null).ToList();
            IEnumerable<MeasurementType> measurementTypes = _measurementTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();
            IEnumerable<PBTemplateCategory> pbTemplateCategories = _pbTemplateCategoryService.Queryable().Where(x => x.DeletedDate == null).ToList();
            IEnumerable<SportsType> sportsTypes = _sportsTypeService.Queryable().Where(x => x.DeletedDate == null && x.IsActive == true).ToList();
            PBActivityCategory pbActivityCategory = (PBActivityCategory)pbActivityCategories.Where(x => x.PBActivityCategoryId == model.PBActivityCategoryId).FirstOrDefault();
            model.UpdatedDate = DateTime.UtcNow;
            var data = _pbActivityService.Find(model.PBActivityId);
            if (ModelState.IsValid)
            {
                var duplicateData = _pbActivityService.Queryable()
                   .Where(x => x.ActivityName == model.ActivityName
                            && x.PBTemplateCategoryId == model.PBTemplateCategoryId
                            && x.PBActivityTypeId == model.PBActivityTypeId
                            && x.PBActivityCategoryId == model.PBActivityCategoryId
                            && x.SecurityType == model.SecurityType
                            && x.MeasurementTypeId == model.MeasurementTypeId
                            && x.MeasurementUnitId == model.MeasurementUnitId
                            && x.MeasurementTypeId2 == model.MeasurementTypeId2
                            && x.MeasurementUnitId2 == model.MeasurementUnitId2
                            && x.MeasurementTypeId3 == model.MeasurementTypeId3
                            && x.IsActive == model.IsActive
                            && x.UseinKPM == model.UseinKPM
                            && x.IsPublished == model.IsPublished
                            && x.IsLowestBest1 == model.IsLowestBest1
                            && x.IsLowestBest2 == model.IsLowestBest2
                            && x.IsLowestBest3 == model.IsLowestBest3
                            && x.UseSet == model.UseSet
                            && x.TotalSets == model.TotalSets
                            && x.TotalReps == model.TotalReps
                            && x.PBActivityId != model.PBActivityId
                            && x.DeletedDate == null).Count();

                if (duplicateData != 0)
                {
                    TempData["AlertMessage"] = "Duplicate Record Cannot be Edited";
                    return RedirectToAction("EditPBActivitySystemType", model.PBActivityId);
                }
                data.UpdatedDate = model.UpdatedDate;
                data.ActivityName = model.ActivityName;
                data.PBTemplateCategoryId = model.PBTemplateCategoryId;
                data.PBActivityTypeId = model.PBActivityTypeId;
                data.PBActivityCategoryId = model.PBActivityCategoryId;
                data.MeasurementTypeId = model.MeasurementTypeId;
                data.MeasurementUnitId = model.MeasurementUnitId;
                data.MeasurementTypeId2 = model.MeasurementTypeId2;
                data.MeasurementUnitId2 = model.MeasurementUnitId2;
                data.MeasurementTypeId3 = model.MeasurementTypeId3;
                data.MeasurementUnitId3 = model.MeasurementUnitId3;
                data.IsLowestBest1 = model.IsLowestBest1;
                data.IsLowestBest2 = model.IsLowestBest2;
                data.IsLowestBest3 = model.IsLowestBest3;
                data.IsPublished = model.IsPublished;
                data.UseinKPM = model.UseinKPM;
                data.UseSet = model.UseSet;
                data.TotalReps = model.TotalReps;
                data.TotalSets = model.TotalSets;
                data.IsActive = model.IsActive;
                _pbActivityService.Update(data);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("PBActivitySystemTypeList");
            }


            ViewBag.measurementUnitIds = new SelectList(measurementUnits, "MeasurementId", "UnitName", model.MeasurementUnitId);
            ViewBag.measurementTypeIds = new SelectList(measurementTypes, "TypeId", "MeasurementName", model.MeasurementTypeId);
            ViewBag.measurementUnitIds2 = new SelectList(measurementUnits, "MeasurementId", "UnitName", model.MeasurementUnitId2);
            ViewBag.measurementTypeIds2 = new SelectList(measurementTypes, "TypeId", "MeasurementName", model.MeasurementTypeId2);
            ViewBag.measurementUnitIds3 = new SelectList(measurementUnits, "MeasurementId", "UnitName", model.MeasurementUnitId3);
            ViewBag.measurementTypeIds3 = new SelectList(measurementTypes, "TypeId", "MeasurementName", model.MeasurementTypeId3);
            ViewBag.PBActivityTypeId = new SelectList(pbActivityTypes, "PBActivityTypeId", "ActivityTypeName", model.PBActivityTypeId);
            ViewBag.PBActivityCategoryId = new SelectList(pbActivityCategories, "PBActivityCategoryId", "ActivityCategoryName", model.PBActivityCategoryId);
            ViewBag.PBTemplateCategoryId = new SelectList(pbTemplateCategories, "PBTemplateCategoryId", "PBTemplateCategoryName", model.PBTemplateCategoryId);
            ViewBag.SportsId = new SelectList(sportsTypes, "SportsId", "SportsName", pbActivityCategory.SportsId);
            return View(model);
        }

        public ActionResult DeletePBActivitySystemType(int id)
        {
            var data = _pbActivityService.Find(id);

            if (data == null)
                return RedirectToAction("PBActivitySystemTypeList");
            try
            {
                data.DeletedDate = DateTime.UtcNow;

                _pbActivityService.Update(data);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("PBActivitySystemTypeList");
            }
            catch (Exception ex)
            {

                return RedirectToAction("PBActivitySystemTypeList");
                //ModelState.AddModelError("", "Account in use. Can't delete");
            }
            return View(data);
        }

        public JsonResult GetActivityTypes(int templateCategoryId)
        {
            List<MySelectModel> ActivityTypes = _pbActivityTypeService.GetActivityTypeDdl(templateCategoryId);
            return Json(ActivityTypes, JsonRequestBehavior.AllowGet);
        }
        public JsonResult GetActivityCategories(int templateCategoryId, int activityTypeId, int? sportsId)
        {
            List<MySelectModel> ActivityCategories = null;
            var activityTypeName = _pbActivityTypeService.GetActivityTypeName(activityTypeId);
            if (activityTypeName == "Exercise")
            {
                ActivityCategories = _pbActivityCategoryService.GetActivityCategoryDdl(templateCategoryId, activityTypeId, sportsId);
            }
            ActivityCategories = _pbActivityCategoryService.GetActivityCategoryDdl(templateCategoryId, activityTypeId, sportsId);
            return Json(ActivityCategories, JsonRequestBehavior.AllowGet);
        }
        #endregion


    }
}