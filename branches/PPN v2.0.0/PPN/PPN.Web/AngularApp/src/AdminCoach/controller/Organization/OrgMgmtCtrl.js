

(function (module) {

    module.controller('OrgMgmtCtrl', ['$scope', 'API', '$location', function ($scope, API, $location) {

        $scope._mgmtList = [];
        var _orgId = 0;
        $scope._orgMgnt = {
            DesignationsIdList: [],
            DesginationsList: [],
        };


        var getDesignations = function (isInit) {

            API.get('/organization/getdesignation').then(function (data) {
                $scope._d1.Desginations = data;

                angular.copy(data, $scope._orgMgnt.DesginationsList);
                var array = $scope._newMgmt.DesignationId.split(',');
                //console.log(array);
                setDesignationsMapping(array);
                if (isInit) {
                    $scope._newMgmt.DesignationId = $scope._d1.Desginations[0].Id;
                }
            });
        };

        var getReportToList = function (isInit) {
            API.get('/organization/getreportto/' + _orgId).then(function (data) {
                $scope._d1.reportToList = data;
                $scope._d1.reportToList.push({ Id: -1, Value: 'None' });
                if (isInit) {
                    $scope._newMgmt.ReportToId = -1;
                }
            });
        };

        var getManagementList = function () {

            API.get('/organization/getmanagement/' + _orgId).then(function (data) {
                // alert(JSON.stringify(data));
                $scope._mgmtList = data;
                //angular.forEach($scope._mgmtList, function (item, index) {
                //    var arrayDesignation = [];
                //    arrayDesignation = item.Designation.split('/');             

                //    if (arrayDesignation && arrayDesignation.length > 0) {
                //        item.DesignationTitle = arrayDesignation[0];
                //    }
                //});

                //angular.forEach($scope._mgmtList, function (item, index) {
                //   var arrayDesignation = [];
                //    arrayDesignation = item.Designation.split('/');

                //    if (arrayDesignation.length > 1)
                //    {
                //        var titleStr = arrayDesignation.toString();
                //        var removedStr = titleStr.replace(arrayDesignation[0] + ',', "");
                //        item.Designation = removedStr;
                //    } else {
                //        item.Designation = arrayDesignation.toString();
                //    }
                //});

            });
        };

        if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
            _orgId = localStorage['_OrgId'];
            // getManagementList();
        }
        else {
            $("#accordion").hide();
        }
        $scope._orgMgnt.arrayString = '';

        var checkTrueList = function () {

            $scope._orgMgnt.DesignationsIdList = [];

            angular.forEach($scope._orgMgnt.DesginationsList, function (data, key) {
                if (data.IsChecked === true) {
                    $scope._orgMgnt.DesignationsIdList.push(data.Id);
                }
            });

            $scope._orgMgnt.arrayString = $scope._orgMgnt.DesignationsIdList.toString();
        };

        $scope.addManagement = function () {
            $scope._newMgmt = {
                ManagementId: 0,
                OrganizationId: _orgId,
                FullName: '',
                DesignationId: '',
                HomePhone: '',
                OfficePhone: '',
                Email: '',
                ReportToId: ''
            };

            $scope.orgMgmtTitle = 'Add Management Contact';
            $scope._d1 = {};
            getDesignations(true);
            getReportToList(true);
            global.slideModalShow('#OrgManagementSlider', '.page-header', 'S');
        };

        $scope.OrgManagementSliderCloseBtn = function () {
            global.slideModalShow('#OrgManagementSlider', '.page-header', 'S');
            $('#OrgManagementSlider.popupSlide').attr('size', '');
        }

        $scope.OrgManagementSliderCompExp = function () {
            global.slideModalMinMax('#OrgManagementSlider', '.page-header', 'S');
        };


        $scope.saveManagement = function () {

            checkTrueList();
            $scope._newMgmt.DesignationId = $scope._orgMgnt.arrayString;



            API.post('/organization/savemanagement', JSON.stringify($scope._newMgmt)).then(function (data) {
                // Get mgmt list
                getManagementList();
                $scope._newMgmt = {};
                global.slideModalShow('#OrgManagementSlider', '.page-header', 'S');
                $('#OrgManagementSlider.popupSlide').attr('size', '');
            });

        };

        var setDesignationsMapping = function (item) {

            angular.forEach($scope._orgMgnt.DesginationsList, function (val, key) {
                angular.forEach(item, function (v, k) {
                    if (v == val.Id) {
                        val.IsChecked = true;
                    }
                });
            });
        };

        $scope.editManagement = function (mgmt) {
            $scope.orgMgmtTitle = 'Edit Management Contact';
            $scope._d1 = {};
            getDesignations(true);
            getReportToList(false);
            $scope._newMgmt = {};
            angular.copy(mgmt, $scope._newMgmt);
            $scope._newMgmt.OrganizationId = _orgId;
            global.slideModalShow('#OrgManagementSlider', '.page-header', 'S');
        }

        $scope.deleteManagement = function (mgmtId) {
            if (confirm('Do you want to delete?')) {
                API.delete('/organization/deletemanagement/' + _orgId + '/' + mgmtId).then(function (data) {
                    getManagementList();
                });
            }
        }

        $scope.getManagementContract = function (e) {

            if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
                _orgId = localStorage['_OrgId'];
                getManagementList();
            }
            else {
                $("#accordion").hide();
            }
        };

        $scope.goToPrintPage = function () {

            window.open(baseURL + '/admin-c#/OrgManagementPrint', '_blank');

        };

    }]);

})(angular.module('AdminCoachModuleSPA'));