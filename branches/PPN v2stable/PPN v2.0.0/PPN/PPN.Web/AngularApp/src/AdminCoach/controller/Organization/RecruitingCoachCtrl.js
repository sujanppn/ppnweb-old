

(function (module) {

    module.controller('RecruitingCoachCtrl', ['$scope', 'API', function ($scope, API) {


        var _orgId = 0;

        if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
            _orgId = localStorage['_OrgId'];
        }

        $scope.TitleList = [];
        $scope.Heading = '';
        $scope._RecruitingCoachList = [];
        $scope._SportsList = [];

        $scope.coachNotes = '';

        var initRecruitingCoach = function () {
            $scope._recruitingCoach = {
                RecruitingCoachId: 0,
                CoachName: "",
                OrganizationId: _orgId,
                Address: "",
                PhoneNo: "",
                Email: "",
                Institute: "",
                DesignationId: "",
                DesignationName: "",
                Notes: "",
                SportsId: ""
            };
        }
        initRecruitingCoach();

        var getSportsList = function () {
            API.get("/SportsType").then(function (data) {
                $scope._SportsList = data;
            });

        };
        getSportsList();


        var GetOrgCoachTitleLookupJson = function () {
            API.get('/OrganizationLookup/GetOrgCoachTitleLookupJson/' + _orgId + '/All').then(function (data) {
                $scope.TitleList = data.COACHTITLE;
                //   $scope._recruitingCoach.DesignationId = $scope.TitleList[0].Id;
            });
        }; GetOrgCoachTitleLookupJson();

        $scope.searchTextRecruitingCoach = "";
        $scope.recruitingCoachGridOptions = {

            dataSource: {
                schema: {
                    data: function (data) {
                        return data["RecruitingCoachList"];
                    },
                    total: function (data) {
                        return data["Pagination"].TotalRecords;
                    }
                },
                transport: {
                    read: function (e) {
                        var dir = "";
                        var field = "";
                        var search = "";
                        if (e.data.sort != undefined && e.data.sort[0] != undefined) {
                            field = e.data.sort[0].field;
                            dir = e.data.sort[0].dir;
                        }

                        var requestData = {
                            PageNumber: e.data.page,
                            PageSize: e.data.pageSize,
                            OrganizationId: _orgId,
                            SearchText: $scope.searchTextRecruitingCoach || "",
                            Dir: dir,
                            Field: field,
                            ShowAll: 0
                        };

                        API.getWithParams('/organization/GetRecruitingCoachList', requestData).then(function (data) {
                            if (data) {
                                e.success(data.Data);
                            }
                        });
                    }
                },
                serverPaging: true,
                serverSorting: true
            },
            pageable: {
                pageSize: 10,
                pageSizes: [10, 20, 50, 100]
            },
            sortable: true,
            columns: [
                { field: "CoachName", title: "Name", width: 150 },
                { field: "DesignationName", title: "Title", width: 120 },
                { field: "Institute", title: "Institute", width: 150 },
                { field: "SportsName", title: "Sport", width: 80 },
                { field: "Address", title: "Address", width: 120 },
                { field: "PhoneNo", title: "Phone", width: 120 },
                { field: "Email", title: "Email", width: 180 },
                { field: "", title: "Notes", width: 100},
                { field: "", title: "Action", width: 150 }
            ],
            rowTemplate: kendo.template($("#recruitingGrid_RowTemplate").html())
        };

        var GetRecruitingCoachList = function () {
            $scope._RecruitingCoachList = [];
            var model = {
                OrganizationId: _orgId,
                PageNumber: 1,
                PageSize: 20,
                SearchText: "",
                ShowAll: 0
            };
            API.getWithParams('/organization/GetRecruitingCoachList', model).then(function (data) {
                console.log(data);
                $scope._RecruitingCoachList = angular.copy(data.Data);
            });

        };
        //GetRecruitingCoachList();
        $scope._refreshRecruitingCoachGrid = function () {
            var grid = $("#recruitingCoachGrid").data("kendoGrid");
            grid.dataSource.page(1);
        }

        $scope.OpenRecruitingCoachCreateSlider = function () {
            $scope.Heading = "Add Recruiting Coach";
            global.slideModalShow('#RecruitingCoachCreateSlider', '.page-header', 'S');
        };

        $scope.SaveRrcruitingCoach = function () {
            API.post('/organization/SaveRecruitingCoach', JSON.stringify($scope._recruitingCoach)).then(function (data) {
                initRecruitingCoach();
                $scope.RecruitingCoachCreateSliderCloseBtn();
                $scope._refreshRecruitingCoachGrid();
            });
        };

        $scope.EditCoachRecruiting = function (item) {
            // var data = global.getMatchedListByProperty($scope._RecruitingCoachList, 'RecruitingCoachId', id);
            $scope._recruitingCoach = item;
            $scope.Heading = "Update Recruiting Coach";
            global.slideModalShow('#RecruitingCoachCreateSlider', '.page-header', 'S');
        }

        $scope.deleteRecruitedCoach = function (id) {

            if (confirm("Are you sure want to delete ?")) {
                API.delete('/Organization/DeleteRecruitingCoach/' + id).then(function (data) {
                    $scope._recruitingCoach = {};
                    //GetRecruitingCoachList();
                    $scope._refreshRecruitingCoachGrid();
                });
            }

        };

        $scope.showNoteView = function (item) {
         
            $scope.coachNotes = item;
            global.slideModalShow('#RecruitingCoachNoteViewSlider', '.page-header', 'S');
           
        };

        $scope.RecruitingCoachNoteViewSliderCloseBtn = function () {           
            global.slideModalShow('#RecruitingCoachNoteViewSlider', '.page-header', 'S');
            $('#RecruitingCoachNoteViewSlider.popupSlide').attr('size', '');
        }

        $scope.RecruitingCoachCreateSliderCloseBtn = function () {
            $scope._refreshRecruitingCoachGrid();
            global.slideModalShow('#RecruitingCoachCreateSlider', '.page-header', 'S');
            $('#RecruitingCoachCreateSlider.popupSlide').attr('size', '');
        }

        $scope.RecruitingCoachCreateSliderCompExp = function () {
            global.slideModalMinMax('#RecruitingCoachCreateSlider', '.page-header', 'S');

        }


    }]);

})(angular.module('AdminCoachModuleSPA'));