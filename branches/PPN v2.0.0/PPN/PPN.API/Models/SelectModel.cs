using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace PPN.API.Models
{
    public partial class SelectModel
    {
        public int Id { get; set; }
        public string Value { get; set; }
        public bool IsChecked { get; set; }
        public string CustomDesc1 { get; set; }
        public string CustomDesc2 { get; set; }
    }
    public class StringSelectModel
    {
        public string Id { get; set; }
        public string Value { get; set; }
    }

    public class SelectModelLookupName
    {
        public int Id { get; set; }
        public string Name { get; set; }
        public string LookupName { get; set; }
        public string SizeType { get; set; }
        public int DisplayOrder { get; set; }
    }

    public class StringModel
    {
        public string URL { get; set; }
    }
}