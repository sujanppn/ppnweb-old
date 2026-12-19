
(function (module) {
    module.controller('GBPlayerListTemplateCtrl', ['$scope', 'API',
        function ($scope, API) {

            var _orgId = 0;
            if (localStorage._OrgId && localStorage["_OrgId"] !== '0') {
                _orgId = localStorage._OrgId;
            }

            $scope._selectedCategoryId = 0;
            $scope._listOfMemberShipCategory = [];
            $scope._selectedPlayer = {};
            $scope._searchPlayerName = "";

            var init = function () {
                $scope.gbModel = {
                    FormDate: new Date(),
                    ToDate: new Date(),
                    OrgMembershipRegistrationId: 0,
                    BillAmount: 0.00,
                    Remarks: '',
                    UserId: 0,
                    OrgMemberShipName: ''
                };
            }; init();

            setTimeout(function () {
                $scope.MemberShipBillGenerateGridOptions = {
                    dataSource: {
                        schema: {
                            data: function (data) {
                                return data["OrgMemberList"] || [];
                            },
                            total: function (data) {
                                return data["Pagination"].TotalRecords || 0;
                            }
                        },
                        transport: {
                            read: function (e) {
                                var dir = "asc";
                                var field = "";
                                if (e.data.sort != undefined && e.data.sort[0] != undefined) {
                                    field = e.data.sort[0].field;
                                    dir = e.data.sort[0].dir;
                                }
                                $scope.filterOptions = {
                                    OrganizationId: _orgId,
                                    OrgMemberShipFeeCategoryId: $scope._selectedCategoryId,
                                    PageNumber: e.data.page,
                                    PageSize: e.data.pageSize,
                                    ShowAll: 0,
                                    SearchText: $scope._searchPlayerName
                                };

                                API.getWithParams('/OrgMembership/GetOrgMembershipList', $scope.filterOptions, true).then(function (data) {

                                    if (data !== undefined && data !== null) {
                                        e.success(data["Data"]);


                                    }
                                    else {
                                        e.success({ "Pagination": { TotalRecords: 0 }, "OrgMemberList": [] });
                                    }

                                }, function (err) {
                                    console.log(err);
                                    e.success({ "Pagination": { TotalRecords: 0 }, "OrgMemberList": [] });
                                });
                            }
                        },
                        pageSize: 50,
                        serverPaging: true,
                        serverSorting: true
                    },
                    rowTemplate: kendo.template($("#MemberShipBillGenerateTemplate").html()),
                    sortable: true,
                    pageable: {
                        pageSize: 50,
                        pageSizes: [50, 100, 150, 200],
                        refresh: true,
                        messages: {
                            itemsPerPage: ""
                        }
                    },
                    columns: [
                        {
                            title: "Image",
                            field: "Image",
                            width: 60
                        }, {
                            title: "Player Name",
                            field: "Name",
                            width: 120
                        },
                        {
                            title: "Membership Begin Date",
                            field: "EffectiveDate",
                            width: 120,
                            headerTemplate: '<span kendo-tooltip k-content="\'Membership Begin Date\'">Membership Begin Date</span>'

                        },
                        {
                            title: "Membership End Date",
                            field: "EffectiveToDate",
                            width: 120,
                            headerTemplate: '<span kendo-tooltip k-content="\'Membership End Date\'">Membership End Date</span>'
                        },
                        {
                            title: "Fee Category",
                            field: "Fee Category",
                            width: 120,
                            headerTemplate: '<span kendo-tooltip k-content="\'Fee Category\'">Fee Category</span>'

                        },
                        {
                            title: "Membership Type",
                            field: "Membership Type",
                            width: 120,
                            headerTemplate: '<span kendo-tooltip k-content="\'Membership Type\'">Membership Type</span>'

                        },
                        {
                            title: "Membership Fee",
                            field: "Membership Fee",
                            width: 100,
                            headerTemplate: '<span kendo-tooltip k-content="\'Membership Fee\'">Membership Fee</span>'

                        },
                        {
                            title: "Action",
                            field: "",
                            width: 120
                        }
                    ]
                };

                var getCategoryList = function () {
                    var filterOptions = {
                        OrganizationId: _orgId,
                        ShowAll: true
                    };
                    API.getWithParams('/OrgMembership/OrgMemberShipFeeCategoryGetV2', filterOptions).then(function (data) {
                        if (data && data['Data'] && data['Data']['m_Item1']) {
                            $scope._listOfMemberShipCategory = data['Data']['m_Item1'];
                            try {
                                $scope._selectedCategoryId = $scope._listOfMemberShipCategory[0].OrgMemberShipFeeCategoryId;
                            } catch (e) {
                                console.log(e);
                            }
                            //getPlayerListFromMembershipCategory(data['Data']['m_Item1'][0].OrgMemberShipFeeCategoryId);
                            var grid = $("#MemberShipBillGenerateGrid").data("kendoGrid");
                            grid.dataSource.page(1);

                        }
                    });
                }; getCategoryList();
            }, 300);

            var date = new Date();
            $scope.defaultUserImage = baseURL + "/Content/assets/images/ppn/user.jpg";

            //         var getPlayerListFromMembershipCategory = function (_memberShipCategory) {
            //             var filterOptions = {
            //                 OrganizationId: _orgId,
            //                 OrgMemberShipFeeCategoryId: _memberShipCategory,
            //                 ShowAll: 1
            //             };
            //             API.getWithParams('/OrgMembership/GetOrgMembershipList', filterOptions, true).then(function (data) {
            //                 if (data.Data) {
            //                     $scope.orgGroupMemberListInView = data.Data.OrgMemberList;
            //                     //var currentDate = moment(new Date().toString()).format("MM/DD/YYYY");
            //                     //for (var i = 0; i < $scope.orgGroupMemberListInView.length; i++) {
            //                     //    var bD = moment.utc($scope.orgGroupMemberListInView[i].EffectiveDate.toString()).format("MM/DD/YYYY");
            //                     //    var eD = moment.utc($scope.orgGroupMemberListInView[i].EffectiveToDate.toString()).format("MM/DD/YYYY");
            //                     //    var r = dateCheck(bD, eD, currentDate);
            //                     //    //console.log(r);
            //                     //    if (r) {
            //                     //        $scope.orgGroupMemberListInView[i].Status = 'Active';
            //                     //    } else {
            //                     //        $scope.orgGroupMemberListInView[i].Status = 'Inactive';
            //                     //    }
            //                     //}
            //                 }
            //	});


            //};

            $scope.reloadMembershipPlayerListGrid = function () {
                var grid = $("#MemberShipBillGenerateGrid").data("kendoGrid");
                grid.dataSource.page(1);
            };

            $scope.getListOfPlayerByCategory = function () {
                $scope._selectedCategoryId = $scope._selectedCategoryId;
                var grid = $("#MemberShipBillGenerateGrid").data("kendoGrid");
                grid.dataSource.page(1);
                // getPlayerListFromMembershipCategory($scope._selectedCategoryId);
            };

            $scope._saveBill = function () {
                API.post('/OrgMembership/OrgMembershipGenerateBill', $scope.gbModel).then(function (res) {
                    $scope.generateBillSliderCloseBtn();
                });
            };

            $scope._generateBill = function (item) {
                init();
                $scope._selectedPlayer = item;
                $scope.gbModel.OrgMembershipRegistrationId = $scope._selectedPlayer.OrgMembershipRegistrationId;
                $scope.gbModel.UserId = $scope._selectedPlayer.UserId;
                $scope.gbModel.OrgMemberShipName = $scope._selectedPlayer.FeeCategory;
                global.slideModalShow('#generateBillSlider', '.page-header', 'S');
            };
            $scope.generateBillSliderCloseBtn = function () {
                global.slideModalShow('#generateBillSlider', '.page-header', 'S');
                $('#generateBillSlider.popupSlide').attr('size', '');
            };
            $scope.generateBillSliderCompExp = function () {
                global.slideModalMinMax('#generateBillSlider', '.page-header', 'S');
            };

        }]);
})(angular.module('AdminCoachModuleSPA'));