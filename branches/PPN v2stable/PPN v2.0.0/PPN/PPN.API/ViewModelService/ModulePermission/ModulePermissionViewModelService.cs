using Microsoft.AspNet.Identity;
using PPN.API.ViewModel;
using PPN.API.ViewModel.ModulePermission;
using PPN.Entities.StoredProcedures.Models.Permission;
using PPN.Service.ModulePermission;
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Threading;
using System.Web;

namespace PPN.API.ViewModelService.ModulePermission
{
    public interface IModulePermissionViewModelService
    {
        CommonResponseModel UpdateModule(ModuleViewModel model);
        CommonResponseModel ListModules(int moduleId = 0);
        CommonResponseModel DeleteModule(int moduleId);
        CommonResponseModel GetPermissionGroupList(int orgId, int roleId = 0);
        CommonResponseModel SavePermissionGroup(PermissionGroupViewModel model);
        CommonResponseModel DeletePermissionGroup(int organizationId, int roleId);
        void GetModulePermissionLookupJSON(ref string lookupJSON, int groupId);
        CommonResponseModel AssignPermissionToGroup(OrgGroupPermissionAssignModuleViewModel model);

    }

    public class ModulePermissionViewModelService : IModulePermissionViewModelService
    {
        private readonly IModulePermissionService _modulePermissionService;
        private readonly CustomUserManager _userManager;
        public ModulePermissionViewModelService(IModulePermissionService modulePermissionService)
        {
            _modulePermissionService = modulePermissionService;
            _userManager = Startup.UserManagerFactory();
        }

        public CommonResponseModel AssignPermissionToGroup(OrgGroupPermissionAssignModuleViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            List<GroupModulePermissionModel> tableType = new List<GroupModulePermissionModel>();

            if (model.ModulePermissions.Any())
            {
                foreach (var modulePermission in model.ModulePermissions)
                {
                    if (modulePermission.PermissionIds.Any())
                    {
                        foreach (var permission in modulePermission.PermissionIds)
                        {
                            tableType.Add(new GroupModulePermissionModel()
                            {
                                GroupId = model.GroupId,
                                ModuleId = modulePermission.ModuleId,
                                PermissionId = permission
                            });
                        }
                    }
                }
            }

            var inputModel = new OrgAssignPermissionModel()
            {
                GroupWithPermission = tableType.AsEnumerable(), // Pass list as a table valued parameter to sp.
                RequestingUserId = user.UserId
            };

            _modulePermissionService.AssignPermissionToGroup(inputModel);
            return new CommonResponseModel();
        }

        public CommonResponseModel DeleteModule(int moduleId)
        {
            var _response = new CommonResponseModel();

            var inputModel = new PPNModuleModel()
            {
                ModuleId = moduleId
            };

            _modulePermissionService.DeleteModule(ref inputModel);

            if (inputModel.MsgType != "OK")
            {
                _response.IsError = true;
            }

            _response.Message.Add(new KeyValue() { Key = "", Value = inputModel.MsgText });
            return _response;
        }

        public CommonResponseModel DeletePermissionGroup(int organizationId, int groupId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var _response = new CommonResponseModel();

            var inputModel = new PermissionGroupDeleteModel()
            {
                OrganizationId = organizationId,
                GroupId = groupId,
                RequestingUserId = user.UserId
            };

            _modulePermissionService.DeletePermissionGroup(ref inputModel);

            if (inputModel.MsgType != "OK")
            {
                _response.IsError = true;
            }

            _response.Message.Add(new KeyValue() { Key = "", Value = inputModel.MsgText });
            return _response;
        }

        public void GetModulePermissionLookupJSON(ref string lookupJSON, int groupId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            _modulePermissionService.GetModulePermissionLookupJSON(ref lookupJSON, groupId, user.UserId);
        }

        public CommonResponseModel GetPermissionGroupList(int orgId, int groupId = 0)
        {
            var _response = new CommonResponseModel() { IsError = false };
            var data = _modulePermissionService.GetPermissionGroupList(orgId, groupId);

            if (data.Count() > 0)
            {
                if (groupId > 0)
                {
                    var firstData = data.FirstOrDefault();
                    PermissionGroupGetModel model = new PermissionGroupGetModel()
                    {
                        OrganizationId = orgId,
                        GroupId = groupId,
                        IsActive = firstData.IsActive,
                        GroupName = firstData.GroupName
                    };
                    _response.Data = model;
                }
                else
                {
                    _response.Data = data;
                }
            }
            else
            {
                _response.IsError = false;
                _response.Message.Add(new KeyValue() { Key = "", Value = "No records found." });
            }
            return _response;
        }

        public CommonResponseModel ListModules(int moduleId = 0)
        {
            var _response = new CommonResponseModel() { IsError = false };
            var data = _modulePermissionService.ListModules(moduleId);

            if (moduleId > 0)
            {
                var firstData = data.FirstOrDefault();
                ModuleViewModel model = new ModuleViewModel()
                {
                    IsActive = firstData.IsActive,
                    ModuleId = firstData.ModuleId,
                    ModuleName = firstData.ModuleName,
                    LookupName = firstData.LookupName
                };
                _response.Data = model;
            }
            else
            {
                _response.Data = data;
            }
            return _response;
        }

        public CommonResponseModel SavePermissionGroup(PermissionGroupViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var _response = new CommonResponseModel();

            var inputModel = new PermissionGroupModel()
            {
                OrganizationId = model.OrganizationId,
                GroupId = model.GroupId ?? 0,
                IsActive = model.IsActive,
                GroupName = model.GroupName,
                RequestingUserId = user.UserId
            };

            _modulePermissionService.SavePermissionGroup(ref inputModel);

            if (inputModel.MsgType != "OK")
            {
                _response.IsError = true;
            }

            _response.Message.Add(new KeyValue() { Key = "", Value = inputModel.MsgText });
            return _response;
        }

        public CommonResponseModel UpdateModule(ModuleViewModel model)
        {
            var _response = new CommonResponseModel();

            var inputModel = new PPNModuleModel()
            {
                ModuleId = model.ModuleId ?? 0,
                ModuleName = model.ModuleName,
                LookupName = model.LookupName,
                IsActive = model.IsActive
            };

            _modulePermissionService.UpdateModule(ref inputModel);

            if (inputModel.MsgType != "OK")
            {
                _response.IsError = true;
            }

            _response.Message.Add(new KeyValue() { Key = "", Value = inputModel.MsgText });
            return _response;
        }
    }
}