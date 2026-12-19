using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Web;

namespace PPN.API.ViewModel.Reservation
{
    public class ReservationTypeInputViewModel
    {
        public int ReservationTypeId { get; set; }

        [Required(ErrorMessage = "Name is required.")]
        public string ReservationTypeName { get; set; }
    }
}