using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Web;

namespace PPN.API.ViewModel.Parent
{
    public class ParentViewModel
    {
    }


    public class ParentPlayerMapViewModel
    {
        [Required]
        [Display(Name = "Sports Id")]
        public int? SportsId { get; set; }
        [Required]
        [Display(Name = "First Name")]
        public string FirstName { get; set; }
        [Required]
        [Display(Name = "Last Name")]
        public string LastName { get; set; }
        [Required]
        [Display(Name = "User Email")]
        public string UserEmail { get; set; }
        [Required]
        [Display(Name = "Date Of Birth")]
        public DateTime? DateOfBirth { get; set; }
        public string Gender { get; set; }
        public int? RelationId { get; set; }
        public int? CountryId { get; set; }

    }

    public class RequestToParentByPlayerModel
    {
        public string FirstName { get; set; }
        public string LastName { get; set; }
        public string Email { get; set; }
        public string RequestFrom { get; set; }
    }
    public class PlayerParentMapRequestEmailViewModel
    {
        public string FirstName { get; set; }
        public string LastName { get; set; }
        public string Email { get; set; }
        public string RequestFromName { get; set; }
        public string Guid { get; set; } 
    } 
}