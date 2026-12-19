using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;

namespace PPN.API.ViewModel.ModulePermission
{
    /// <summary>
    /// Setting up object for PPNModule.
    /// </summary>
    public class ModuleViewModel
    {
        /// <summary>
        /// Constructor
        /// </summary>
        public ModuleViewModel()
        {
            //Setting the default property of Isactive to true.
            IsActive = true;
        }

        /// <summary>
        /// ModuleId
        /// </summary>
        /// 
        public int? ModuleId { get; set; }

        /// <summary>
        /// Module Name
        /// </summary>
        /// 
        [Required(AllowEmptyStrings = false, ErrorMessage = "Module name is required.")]
        [Display(Name = "Module Name")]
        public string ModuleName { get; set; }

        /// <summary>
        /// Lookup Name
        /// </summary>
        /// 
        [Display(Name = "Lookup Name")]
        public string LookupName { get; set; }

        /// <summary>
        /// IsActive : Default value is true.
        /// </summary>
        /// 
        [Display(Name = "Is Active?")]
        public bool IsActive { get; set; }

    }

    public class PermissionGroupViewModel {
        /// <summary>
        /// Constructor
        /// </summary>
        public PermissionGroupViewModel()
        {
            //Setting the default property of Isactive to true.
            IsActive = true;
        }

        /// <summary>
        /// GroupId
        /// </summary>
        /// 
        public int? GroupId { get; set; }

        /// <summary>
        /// Group Name
        /// </summary>
        /// 
        [Required(AllowEmptyStrings = false, ErrorMessage = "Group name is required.")]
        [Display(Name = "Group Name")]
        public string GroupName { get; set; }

        /// <summary>
        /// Lookup Name
        /// </summary>
        /// 
        [Display(Name = "Organization")]
        public int OrganizationId { get; set; }

        /// <summary>
        /// IsActive : Default value is true.
        /// </summary>
        /// 
        [Display(Name = "Is Active?")]
        public bool IsActive { get; set; }
    }

    /// <summary>
    /// Mapping Role with Permissions
    /// </summary>
    public class OrgGroupPermissionAssignModuleViewModel {
        /// <summary>
        /// Id
        /// </summary>
        public int? Id { get; set; }

        /// <summary>
        /// GroupId
        /// </summary>
        public int GroupId { get; set; }

        /// <summary>
        /// Module Permission as List
        /// </summary>
        public List<ModulePermissionViewModel> ModulePermissions { get; set; }
    }

    public class ModulePermissionViewModel
    {
        public int ModuleId { get; set; }
        public List<int> PermissionIds { get; set; }
    }
}