

(function (module) {

    module.controller('OrgQueuedEmailCtrl', ['$scope', 'API', '$http', '$window', function ($scope, API, $http, $window) {

        $window.document.title = "Email Logs";

        var _orgId = 0;

        if (localStorage._OrgId) {
            _orgId = localStorage._OrgId;
        }

        //var date = new Date();
        //var currentDate = (date.getMonth() + 1) + '/' + date.getDate() + '/' + date.getFullYear();
        //var d = new Date(); // today!
        //var x = 30; // go back 30 days!
        //d.setDate(d.getDate() - x);
        //var startdate = (d.getMonth() + 1) + '/' + d.getDate() + '/' + d.getFullYear();

        $scope.filterModel = {

            StartDate: '',
            EndDate: '',
            ToEmail: '',
        };


        $scope.isClickedSearch = false;

        $scope.OrgQueuedEmailGridOptions = {
            dataSource: {
                schema: {
                    data: function (data) {
                        return data.Data || [];
                    },
                    total: function (data) {
                        try {
                            return data.Total || 0;
                        } catch (e) {

                            return 0;
                        }
                    }
                },
                transport: {
                    read: function (e) {

                        var dir = "";
                        var field = "";
                        if (e.data.sort != undefined && e.data.sort[0] != undefined) {
                            field = e.data.sort[0].field;
                            dir = e.data.sort[0].dir;
                        }

                        var filterOptions = {
                            organizationId: _orgId,
                            PageNumber: $scope.isClickedSearch ? 1 : e.data.page,
                            PageSize: e.data.pageSize,
                            Dir: dir,
                            Field: field,
                            SearchStartDate: $scope.filterModel.StartDate,
                            SearchEndDate: $scope.filterModel.EndDate,
                            SearchFromEmail: '',
                            SearchToEmail: $scope.filterModel.ToEmail,
                            GoDirectlyToNumber: '',
                        };

                        API.getWithParams('/Organization/QueuedEmailGet', filterOptions, { ShowLoader: true }).then(function (data) {

                            // data = data.Data;
                            if (data !== undefined && data !== null) {

                                e.success(data);
                            }
                            else {

                                e.success({ Data: [], Total: 0 });
                            }
                            $scope.isClickedSearch = false;
                        }, function (err) {
                            e.success({ Data: [], Total: 0 });
                            $scope.isClickedSearch = false;
                        });

                    }
                },
                pageSize: 10,
                serverPaging: true,
                serverSorting: false
            },
            rowTemplate: kendo.template($("#OrgQueuedEmailTemplate").html()),
            sortable: true,
            //noRecords: true,
            pageable: {
                pageSize: 50,
                pageSizes: [50, 100, 200, 500],
                refresh: true,
            },
            columns: [
                  { field: "Subject", title: "Subject", width: 220 },
                  //{ field: "From", title: "From", width: "13%" },
                  //{ field: "FromName", title: "From Name", width: "13%" },
                  { field: "To", title: "To", width: 180 },
                  { field: "ToName", title: "To Name", width: 150 },
                  { field: "CC", title: "CC", width: 200 },
                  { field: "CreatedOnUtc", title: "Created Date", width: 120 },
                  { field: "SentOnUtc", title: "Sent Date", width: 120 },
                  { field: "", title: "", width: 60 },
            ]
        };

        $scope.reloadQueuedEmailGrid = function () {
            try {
                $scope.isClickedSearch = true;
                $scope.OrgQueuedEmailGrid.dataSource.read();

            } catch (e) {
                console.log(e);
            }
        };

        $scope.bodyMessage = '';
        $scope.showView = function (body) {
            $scope.bodyMessage = body;
            global.slideModalShow('#OrgQueuedEmailSlider', '.page-header', 'M');

            setTimeout(function () {
				$($("#txtNarrative").data().kendoEditor.body).attr("contenteditable", false);
				var editor = $("#txtNarrative").data("kendoEditor");
				$(editor.body).find("a").attr("target", "_blank");
            }, 100);

        };


        $scope.OrgQueuedEmailSliderCloseBtn = function () {
            //slideOn('#performanceCenter', '.page-header');
            global.slideModalShow('#OrgQueuedEmailSlider', '.page-header', 'M');
            $('#OrgQueuedEmailSlider.popupSlide').removeAttr('size');

        };

        $scope.OrgQueuedEmailSliderCompExp = function () {
            //slideOn('#performanceCenter', '.page-header');
            global.slideModalMinMax('#OrgQueuedEmailSlider', '.page-header');
        };

    }]);

})(angular.module('AdminCoachModuleSPA'));