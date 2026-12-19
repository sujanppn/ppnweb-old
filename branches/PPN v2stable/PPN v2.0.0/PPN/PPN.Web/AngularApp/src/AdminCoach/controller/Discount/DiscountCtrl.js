
(function (module) {

    module.controller('DiscountCtrl', ['$scope', 'API', '$compile', '$window', '$location', '$timeout', '$filter',
        function ($scope, API, $compile, $window, $location, $timeout, $filter) {

            var _orgId = 0;

            if (localStorage._OrgId && localStorage._OrgId !== '0') {
                _orgId = localStorage._OrgId;
            }

            setTimeout(function () {
                $scope.discountsGridOptions = {
                    dataSource: {
                        schema: {
                            data: function (data) {
                                return data["DiscountsList"] || [];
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
                                    PageNumber: e.data.page,
                                    PageSize: e.data.pageSize,
                                    Dir: dir,
                                    Field: field
                                }
                                if (_orgId && _orgId != '0') {
                                    API.getWithParams('/Discount/GetOrgDiscount', $scope.filterOptions, true).then(function (data) {

                                        if (data !== undefined && data !== null) {
                                            e.success(data["Data"]);
                                        }
                                        else {
                                            e.success({ "Pagination": { TotalRecords: 0 }, "DiscountsList": [] });
                                        }

                                    }, function (err) {
                                        console.log(err);
                                        e.success({ "Pagination": { TotalRecords: 0 }, "DiscountsList": [] });
                                    });
                                } else {
                                    e.success({ "Pagination": { TotalRecords: 0 }, "DiscountsList": [] });
                                }
                            }
                        },
                        pageSize: 25,
                        serverPaging: true,
                        serverSorting: true
                    },
                    rowTemplate: kendo.template($("#discountsRowTemplate").html()),
                    sortable: true,
                    pageable: {
                        pageSize: 25,
                        pageSizes: [25, 50, 75, 100],
                        refresh: true,
                        messages: {
                            itemsPerPage: ""
                        }
                    },
                    columns: [
                    {
                        title: "Discount Code",
                        field: "CouponCode",
                        width: 50

                    },
                    {
                        title: "Description",
                        field: "DiscountName",
                        width: 100
                    },
                    {
                        title: "Discount Amount",
                        field: "DiscountAmount",
                        width: 60
                    },
                    {
                        title: "Discount %",
                        field: "DiscountPercentage",
                        width: 40
                    },
                    {
                        title: "Max Discount Amount",
                        field: "MaximumDiscountAmount",
                        width: 60
                    },
                    {
                        title: "Start Date",
                        field: "EffectiveDate",
                        width: 75
                    },
                    {
                        title: "End Date",
                        field: "EffectiveToDate",
                        width: 75
                    },
                    {
                        title: "Limitation",
                        field: "LimitationTimes",
                        width: 35
                    },
                    {
                        title: "Type",
                        field: "DiscountTypeName",
                        width: 25
                    },
                    {
                        title: "Action",
                        width: 40
                    }]
                };

            });

            $scope.callDiscoutLstGrid = function () {
                try {
                    $scope.discountsGrid.dataSource.read();
                } catch (ex) {
                    console.log(ex);
                }

            };

            $scope.addDiscountDetails = function () {
                $scope.$broadcast('callAddFunctionOfAddEditDiscountCtrl');
            };

            $scope.editDiscountDetails = function (item) {
                $scope.$broadcast('callEditFunctionOfAddEditDiscountCtrl', { DiscountData: item });
            };

            global.sliderResize();

        }]);

})(angular.module('AdminCoachModuleSPA'));
