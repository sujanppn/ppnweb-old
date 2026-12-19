using System;
using Repository.Pattern.Ef6;
using System.Collections.Generic;

namespace PPN.Entities.Models.Lookups
{
    public class StateProvince : Entity
    {
        public StateProvince()
        {
            //this.Address = new List<Address>();
        }
        public int StateId { get; set; }
        public int CountryId { get; set; }
        public string StateName { get; set; }
        public string Abbreviation { get; set; }
        public bool Published { get; set; }
        public int DisplayOrder { get; set; }
        public int? CreatedBy { get; set; }
        public DateTime? CreatedDate { get; set; }
        public int? UpdatedBy { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public int? DeletedBy { get; set; }
        public DateTime? DeletedDate { get; set; }
        //public virtual List<Address> Address { get; set; }
    }
}
