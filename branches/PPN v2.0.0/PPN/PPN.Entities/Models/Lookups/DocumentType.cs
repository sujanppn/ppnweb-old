using System;
using Repository.Pattern.Ef6;

namespace PPN.Entities.Models.Lookups
{    public class DocumentType:Entity{        public int DocumentTypeId {get;set;}        public string DocumentName {get;set;}        public int DisplayOrder {get;set;}        public bool IsActive {get;set;}        public int? CreatedBy {get;set;}        public DateTime? CreatedDate {get;set;}        public int? UpdatedBy {get;set;}        public DateTime? UpdatedDate {get;set;}        public int? DeletedBy {get;set;}        public DateTime? DeletedDate {get;set;}
        public int? MaxNumber { get; set; }        public bool? IsForSystem { get; set; }    }}