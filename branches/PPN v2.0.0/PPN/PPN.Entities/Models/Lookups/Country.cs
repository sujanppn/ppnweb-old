using System;
using System.Collections.Generic;
using Repository.Pattern.Ef6;

namespace PPN.Entities.Models.Lookups
{
    public class Country : Entity
    {
        public Country()
        {
            this.Address = new List<Address>();
        }
        public int CountryId { get; set; }
        public string CountryName { get; set; }
        public bool AllowsBilling { get; set; }
        public string TwoLetterIsoCode { get; set; }
        public string ThreeLetterIsoCode { get; set; }
        public int NumericIsoCode { get; set; }
        public bool Published { get; set; }
        public int DisplayOrder { get; set; }
        public int? CreatedBy { get; set; }
        public DateTime? CreatedDate { get; set; }
        public int? UpdatedBy { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public int? DeletedBy { get; set; }
        public DateTime? DeletedDate { get; set; }
        public virtual List<Address> Address { get; set; }
    }
}
