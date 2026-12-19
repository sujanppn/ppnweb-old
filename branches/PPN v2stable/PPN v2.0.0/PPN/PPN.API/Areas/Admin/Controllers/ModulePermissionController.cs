using PPN.API.ViewModel;
using PPN.API.ViewModel.ModulePermission;
using PPN.API.ViewModelService.ModulePermission;
using System.Linq;
using System.Web.Mvc;

namespace PPN.API.Areas.Admin.Controllers
{
    [Authorize(Users = "admin")]
    public class ModulePermissionController : Controller
    {
        private readonly IModulePermissionViewModelService _modulePermissionViewModelService;
        public ModulePermissionController(IModulePermissionViewModelService modulePermissionViewModelService)
        {
            _modulePermissionViewModelService = modulePermissionViewModelService;
        }
        /// <summary>
        /// List all PPN modules
        /// </summary>
        /// <returns>View</returns>
        public ViewResult ModuleListing()
        {
            var response = _modulePermissionViewModelService.ListModules(0);
            return View(response.Data);
        }

        public ViewResult CreateModule()
        {
            return View(new ModuleViewModel());
        }

        [HttpPost]
        public ActionResult CreateModule(ModuleViewModel model)
        {
            CommonResponseModel _response = new CommonResponseModel();
            if (ModelState.IsValid)
            {
                _response = _modulePermissionViewModelService.UpdateModule(model);
                if (_response.IsError)
                {
                    if (_response.Message.Any())
                    {
                        foreach (var item in _response.Message)
                        {
                            ModelState.AddModelError("", item.Value);
                        }
                    }
                    return View(model);
                }
            }
            else
            {
                ModelState.AddModelError("", "Model state is invalid.");
                return View(model);
            }

            return RedirectToAction("ModuleListing");
        }

        public ViewResult UpdateModule(int? moduleId)
        {
            CommonResponseModel response = new CommonResponseModel();
            if (moduleId.HasValue)
            {
                response = _modulePermissionViewModelService.ListModules(moduleId.Value);
            }
            return View(response.Data);
        }

        public ViewResult DeleteModule(int? moduleId)
        {
            CommonResponseModel response = new CommonResponseModel();
            if (moduleId.HasValue)
            {
                response = _modulePermissionViewModelService.ListModules(moduleId.Value);
            }
            return View(response.Data);
        }

        [HttpPost]
        public ActionResult DeleteModule(ModuleViewModel model)
        {
            CommonResponseModel _response = new CommonResponseModel();

            _response = _modulePermissionViewModelService.DeleteModule(model.ModuleId.Value);
            if (_response.IsError)
            {
                if (_response.Message.Any())
                {
                    foreach (var item in _response.Message)
                    {
                        ModelState.AddModelError("", item.Value);
                    }
                }
                return View(model);
            }

            return RedirectToAction("ModuleListing");
        }
    }
}