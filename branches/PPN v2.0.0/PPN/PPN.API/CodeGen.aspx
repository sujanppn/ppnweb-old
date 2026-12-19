<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="CodeGen.aspx.cs" Inherits="PPN.API.CodeGen" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Code Generator:: PPN</title>
<link href="Content/bootstrap.min.css" rel="stylesheet" />
    <link rel="stylesheet" href="http://maxcdn.bootstrapcdn.com/bootstrap/3.3.2/css/bootstrap.min.css">
</head>


<body>
    <form id="form1" runat="server">
        <div class="form-inline">
            <div class="form-group" style="margin-top: 30px;">
                <label class="">Table:</label>
                <asp:DropDownList ID="ddlTableList" CssClass="form-control dropdown-100" runat="server" />
                
                    <asp:Button runat="server" ID="btnGo1" Text="Go" OnClick="btnGo1_Click" CssClass="btn btn-default" />
              

            </div>
        </div>


 

    
    <div class="row">
        <div class="col-md-10">
            <asp:GridView ID="gvDataset" CssClass="table table-bordered" AutoGenerateColumns="true" runat="server" />
        </div>
    </div>
        <div class="row">
            <div class="col-md-12">
                <div class="form-horizontal">
                    <hr />
                    <div class="form-group">
                        <div class="col-md-2">
                            <b>Get INPUT Model</b>
                        </div>
                        <div class="col-md-8">
                            <textarea id="txtInputGetModel" class="form-control" rows="16" visible="false" runat="server"></textarea>
                        </div>
                    </div>
                    <hr />
                    <div class="form-group">
                        <div class="col-md-2">
                            <b>Update INPUT Model</b>
                        </div>
                        <div class="col-md-8">
                            <textarea id="txtInputUpdateModel" class="form-control" rows="16" visible="false" runat="server"></textarea>
                        </div>
                    </div>
                    <hr />
                    <div class="form-group">
                        <div class="col-md-2">
                            <b>Get Stored Procedure</b>
                        </div>
                        <div class="col-md-8">
                            <textarea id="txtInputGetSP" class="form-control" rows="16" visible="false" runat="server"></textarea>
                        </div>
                    </div>
                    <hr />
                    <div class="form-group">
                        <div class="col-md-2">
                            <b>Update Stored Procedure</b>
                        </div>
                        <div class="col-md-8">
                            <textarea id="txtInputUpdateSP" class="form-control" rows="16" visible="false" runat="server"></textarea>
                        </div>
                    </div>
                    <hr />
                </div>

            </div>
        </div>
    </form>
</body>
</html>
