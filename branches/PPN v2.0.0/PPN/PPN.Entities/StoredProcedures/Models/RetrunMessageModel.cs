namespace PPN.Entities.StoredProcedures.Models
{
    public class ReturnMessageModel
    {
        public int MsgTemplateId { get; set; }
        public string MsgCode { get; set; }
        public string MsgType { get; set; }
        public string MsgText { get; set; }
        public string MsgDetails { get; set; }

    }
    public class CommonReturnMessageModel
    {
        public string MsgCode { get; set; }
        public string MsgType { get; set; }
        public string MsgText { get; set; }
    }
}
