
(function (module) {

    module.controller('LicenseViewCtrl', ['$scope', 'API', '$compile', '$location', '$timeout', '$templateCache', '$route',
   function ($scope, API, $compile, $location, $timeout, $templateCache, $route) {

       var _userType = "";
       if (localStorage._UserType) {
           _userType = localStorage._UserType;
       }

       var _sportsID = 0;
       $scope._sportsName = "";
       if (localStorage._SelectedSportsId && localStorage._SelectedSportsId !== '0') {
           _sportsID = parseInt(localStorage._SelectedSportsId);
           $scope._sportsName = localStorage._SelectedSportsName.toLowerCase();
       }

       $scope._newLicense = {
           PlayerLicenseId: 0,
           LicenseTypeId: 0,
           EffectiveFromDate: moment().format("MM/DD/YYYY"),
           EffectiveToDate: "",
           TotalPeriodInMonth: 1
       };

       $scope._selectedLicense = {};
       $scope._licenseTypeLookup = [];
       $scope._licenseSubTypeLookup = [];
       $scope.isRenew = false;
       
       var combineLicenseDetails = function () {

           try {

               var tempFeatures = [], tempSubType = {}, tempSubTypeId = 0;
               for (var i = 0; i < $scope._licenseDetail.LicenseTypeDetailViewModel.length; i++) {
                   $scope._licenseDetail.LicenseTypeDetailViewModel[i].LicenseFeatures = [];
                   $scope._licenseDetail.LicenseTypeDetailViewModel[i].LicenseSubTypeName = "";
                   tempSubTypeId = $scope._licenseDetail.LicenseTypeDetailViewModel[i].LicenseSubTypeId;

                   if (tempSubTypeId > 0) {
                       tempSubType = global.getMatchedPropertyByProperty($scope._licenseDetail.LicenseSubTypeViewModel, "LicenseSubTypeId", $scope._licenseDetail.LicenseTypeDetailViewModel[i].LicenseSubTypeId, null);
                       if (tempSubType !== null) {
                           $scope._licenseDetail.LicenseTypeDetailViewModel[i].LicenseSubTypeName = tempSubType.LicenseSubTypeName;
                       }
                   }

                   tempFeatures = global.getMatchedListByProperty($scope._licenseDetail.LicenseFeatures, "LicenseTypeId", $scope._licenseDetail.LicenseTypeDetailViewModel[i].LicenseTypeId);

                   if (tempFeatures !== null) {
                       tempFeatures = global.getMatchedListByProperty(tempFeatures, "LicenseSubTypeId", $scope._licenseDetail.LicenseTypeDetailViewModel[i].LicenseSubTypeId);
                       if (tempFeatures !== null) {
                           for (var j = 0; j < tempFeatures.length; j++) {
                               $scope._licenseDetail.LicenseTypeDetailViewModel[i].LicenseFeatures.push(tempFeatures[j].FeatureName);
                           }
                       }

                   }

               }

           } catch (e) {
               console.log(e);
           }
       }

       var selectPackage = function (init) {
           if (init) {
               var tempLicenseTypeId = $scope._licenseDetail.LicenseTypeViewModel[0].LicenseTypeId;
               var tempLicenseSubTypeList = global.getMatchedListByProperty($scope._licenseDetail.LicenseTypeDetailViewModel, "LicenseTypeId", tempLicenseTypeId);

               if (tempLicenseSubTypeList !== null) {
                   $scope._selectedLicense = tempLicenseSubTypeList[0];
                   $scope._newLicense.LicenseTypeId = tempLicenseTypeId;
                   $scope._newLicense.LicenseSubTypeId = $scope._selectedLicense.LicenseSubTypeId;
               }
               else {
                   $scope._selectedLicense = {};
               }
           }
           else {
               var tempLicenseSubTypeList = global.getMatchedListByProperty($scope._licenseDetail.LicenseTypeDetailViewModel, "LicenseTypeId", $scope._newLicense.LicenseTypeId);

               if (tempLicenseSubTypeList !== null) {
                   $scope._selectedLicense = tempLicenseSubTypeList[0];
               }
               else {
                   $scope._selectedLicense = {};
               }
           }
       }

       var getLicenseDescription = function (init) {
           API.get("/License/GetLicenseDescriptions/" + _userType).then(function (data) {
               if (data && data.Data) {
                   $scope._licenseDetail = data.Data;
                   //$scope._licenseTypeLookup = $scope._licenseDetail.LicenseTypeViewModel;

                   var tempLicenseTypeLookup = $scope._licenseDetail.LicenseTypeViewModel;

                   for (var i = 0; i < tempLicenseTypeLookup.length; i++) {
                       if (tempLicenseTypeLookup[i].LookupName !== 'enterprise') {
                           $scope._licenseTypeLookup.push(tempLicenseTypeLookup[i]);
                       }
                   }

                   combineLicenseDetails();
                   selectPackage(true);

                   //if ($scope.isRenew === true) {
                   //    // set min date to end of active license
                   //    $("#EffectiveFromDate").data("kendoDatePicker").min($scope._newLicense.EffectiveFromDate);
                   //    //$scope._onSelectPlan($scope._newLicense.LicenseTypeId, $scope._newLicense.LicenseSubTypeId);
                   //}
                   $scope.calculateNetAmount();
               }
               
           });
       }

       $scope.$on('ViewPlayerLicensePlans', function (event, params) {
           //console.log(params);
           if (params.PlayerLicenseId && params.LicenseTypeId) {
               $scope._newLicense.PlayerLicenseId = params.PlayerLicenseId;
               $scope._newLicense.LicenseTypeId = params.LicenseTypeId;
               $scope._newLicense.EffectiveFromDate = moment.utc(kendo.date.addDays(new Date(params.EffectiveToDate), 1)).format("MMM DD, YYYY");

               $scope.isRenew = true;
           }
           else {
               $scope.isRenew = false;
           }
           global.slideModalShow('#licenseSlider', '.page-header', 'L');
           getLicenseDescription();
       });

       $scope.switchLicenseType = function (licenseTypeId) {
           if (!licenseTypeId) {
               $scope._newLicense.LicenseTypeId = 0;
               $scope._newLicense.LicenseSubTypeId = 0;
               return;
           }

           var tempSubTypeList = global.getMatchedListByProperty($scope._licenseDetail.LicenseTypeDetailViewModel, "LicenseTypeId", $scope._selectedLicense.LicenseTypeId);

           if (tempSubTypeList !== null) {
               $scope._licenseSubTypeLookup = tempSubTypeList;
           }
           else {
               $scope._licenseSubTypeLookup = [];
           }
       }

       $scope.switchLicenseSubType = function (licenseSubTypeId) {
           if (!licenseSubTypeId) {
               return;
           }

           selectPackage(false);
           console.log($scope._selectedLicense);
       }

       $scope._netCost = 0;
       $scope._playerCost = 0;
       $scope._playerLicenseCost = 0;
       $scope._additionalCost = 0;

       $scope.calculateNetAmount = function () {
           //console.log($scope._selectedLicense);
           var playerLicenseRate = $scope._selectedLicense.PlayerLicenseRate || 20;

           if ($scope._newLicense.TotalPeriodInMonth) {
               $scope._netCost = playerLicenseRate * $scope._newLicense.TotalPeriodInMonth;
           }
           else {
               $scope._netCost = 0;
           }
       }

       $scope.requestPlayerLicense = function () {

           var saveObj = {
               PlayerLicenseId: $scope._newLicense.PlayerLicenseId || 0,
               PlayerLicenseName: $scope._newLicense.PlayerLicenseName,
               LicenseTypeId: $scope._newLicense.LicenseTypeId,
               EffectiveFromDate: $scope._newLicense.EffectiveFromDate,
               TotalPeriodInMonth: $scope._newLicense.TotalPeriodInMonth,
               LicensePrice: $scope._netCost
           };

           var saveURL = "/License/PlayerLicenseAdd";
           if ($scope.isRenew === true) {
               saveURL = "/License/PlayerLicenseRenew";
           }
           
           //console.log(JSON.stringify(saveObj));
           //return;
           API.post(saveURL, JSON.stringify(saveObj)).then(function () {
               global.slideModalShow('#licenseSlider', '.page-header', 'L');
               $templateCache.remove($route.current.templateUrl);
               //$route.reload();
               $timeout(function () {
                   location.reload();
               }, 500);
               //$scope.$emit('ReloadPlayerLicenseList');
               //$location.url('/orglicense');
           });
       }

       $scope._onSelectPlan = function (licenseTypeId, licenseSubTypeId) {

           $scope._newLicense.LicenseTypeId = licenseTypeId;
           $scope._newLicense.LicenseSubTypeId = licenseSubTypeId;

           //$scope._selectedLicense.SelectedSubType = global.getMatchedPropertyByProperty($scope._selectedLicense.SubTypes, "LicenseSubTypeId", licenseSubTypeId, null);

       }

       $scope.licenseSliderCompExp = function () {
           global.slideModalMinMax('#licenseSlider', '.page-header', 'L');
       }

       $scope.licenseSliderCloseBtn = function () {
           global.slideModalShow('#licenseSlider', '.page-header', 'L');
       }


   }]);

    module.controller('PlayerLicenseCtrl', ['$scope', 'API', '$compile', '$location',
    function ($scope, API, $compile, $location) {

        document.title = 'My License';

        $scope._playerActiveLicenseList = [];
        $scope._noLicenseText = "";

        var hasOrgAttached = function (license) {

            var orgId = (license.OrganizationId && license.OrganizationId !== '0') ? license.OrganizationId : "";
            var fromDate = license.PlayerOrgFromDate ? moment.utc(license.PlayerOrgFromDate) : "";
            var toDate = license.PlayerOrgToDate ? moment.utc(license.PlayerOrgToDate) : "";
            var returnFlag = false;

            if (orgId) {
                if (toDate) {
                    if (fromDate > toDate) {
                        returnFlag = true;
                    }
                }
                else {
                    returnFlag = true;
                }
            }
            return returnFlag;
        }

        var getActiveLicenseForPlayer = function () {
            API.get('/License/PlayerActiveLicenseGet').then(function (data) {
                
                if (data.Data && data.Data.length) {
                    for (var i = 0; i < data.Data.length; i++) {
                        data.Data[i].HasOrgAttached = hasOrgAttached(data.Data[i]);
                    }

                    $scope._playerActiveLicenseList = data.Data;
                }
                else {
                    $scope._playerActiveLicenseList = [];
                    $scope._noLicenseText = "NO LICENSE";
                }
            });
        }
        getActiveLicenseForPlayer();

        $scope.addLicense = function () {
            $scope.$broadcast('ViewPlayerLicensePlans', {});
        }

        $scope.renewPlayerLicense = function (license) {
            license = license || {};
            $scope.$broadcast('ViewPlayerLicensePlans', license);
        }

        $scope.$on('ReloadPlayerLicenseList', function (event) {
            getActiveLicenseForPlayer();
        });
        
        $scope.mapLicense = function () {

            var licenseList = [];
            var tempLicenseName = "";

            for (var i = 0; i < $scope._playerActiveLicenseList.length; i++) {

                if ($scope._playerActiveLicenseList[i].PlayerLicenseName) {
                    tempLicenseName = $scope._playerActiveLicenseList[i].PlayerLicenseName;
                }
                else {
                    tempLicenseName = $scope._playerActiveLicenseList[i].LicenseTypeName;
                }

                licenseList.push({ 
                    LicenseId: $scope._playerActiveLicenseList[i].LicenseId,
                    PlayerLicenseName: tempLicenseName
                });
            }

            $scope.$broadcast('ViewPlayerLicenseMapList', licenseList);

        }

        $scope.playerBill = {};
        $scope.getPlayerCurrentBill = function () {

            API.get('/License/GetPlayerCurrentBill').then(function (data) {
                
                if (data && data.Data)
                {
                    $scope.playerBill = data.Data;
                    localStorage._TotalDueBalance = $scope.playerBill.TotalDueBalance;

                }

            });

        };
        $scope.getPlayerCurrentBill();

        $scope.payNow = function () {
            $scope.$broadcast('openCreditCardSlider');
        }
        
        $scope._detachOrgFromLicense = function (playerLicenseForOrgId) {
            if (confirm("Are you sure?")) {
                API.delete("/License/PlayerLicenseForOrgRemove/" + playerLicenseForOrgId).then(function (data) {
                    getActiveLicenseForPlayer();
                });
            }
        }

        $scope.playerLicensePrint = function () {
            window.print();
        };

        $scope.downloadPlayerLicensePdf = function () {
            var pdf = new jsPDF('l', 'pt', 'a4');

            //top header with light grey background
            pdf.setFillColor(232, 232, 232);
            pdf.rect(30, 60, 780, 60, 'F');


            //top header texts

            pdf.setFontType("normal");
            pdf.setFontSize(11);
            pdf.setTextColor(120, 117, 117);
            pdf.text("Invoice Date : " + moment.utc($scope.playerBill.InvoiceDate).format("MMM DD, YYYY"), 40, 80);

            pdf.setFontType("normal");
            pdf.setFontSize(11);
            pdf.setTextColor(120, 117, 117);
            pdf.text("Invoice Number : " + $scope.playerBill.InvoiceNumber, 40, 95);

            pdf.setFontType("normal");
            pdf.setFontSize(11);
            pdf.setTextColor(120, 117, 117);
            pdf.text("Account Holder : " + $scope.playerBill.UserFullName, 40, 110);

            //Billing summary box header

            pdf.setFillColor(255, 140, 33);
            pdf.rect(30, 130, 200, 30, 'F');

            pdf.setFontType("bold");
            pdf.setFontSize(14);
            pdf.setTextColor(255, 255, 255);
            pdf.text("Billing Summary", 40, 150);

            //Item Description box header

            pdf.setFillColor(255, 140, 33);
            pdf.rect(240, 130, 380, 30, 'F');

            pdf.setFontType("bold");
            pdf.setFontSize(14);
            pdf.setTextColor(255, 255, 255);
            pdf.text("Item Description", 250, 150);

            //Amount box header

            pdf.setFillColor(255, 140, 33);
            pdf.rect(620, 130, 190, 30, 'F');

            pdf.setFontType("bold");
            pdf.setFontSize(14);
            pdf.setTextColor(255, 255, 255);
            pdf.text("Amount", 630, 150);

            //Billing summary box body

            pdf.setFillColor(232, 232, 232);
            pdf.rect(30, 170, 200, 260, 'F');

            // Item Description box body

            pdf.setFillColor(232, 232, 232);
            pdf.rect(240, 170, 380, 190, 'F');

            // Amount box body

            pdf.setFillColor(232, 232, 232);
            pdf.rect(620, 170, 190, 190, 'F');

            // total summary box body

            pdf.setDrawColor(232, 232, 232);
            pdf.rect(240, 370, 570, 60, 'S');

            // item description items seperator

            pdf.setDrawColor(204, 204, 204);
            pdf.line(240, 255, 810, 255);


            //Billing summary items


            pdf.setFontType("bold");
            pdf.setFontSize(13);
            pdf.setTextColor(132, 119, 119);
            pdf.text("Billing Period", 40, 190);

            pdf.setFontType("normal");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text(moment.utc($scope.playerBill.BillFromDate).format("MMM DD, YYYY") + " - " + moment.utc($scope.playerBill.BillToDate).format("MMM DD, YYYY"), 40, 208);


            //item description body items



            pdf.setFontType("bold");
            pdf.setFontSize(13);
            pdf.setTextColor(132, 119, 119);
            pdf.text("Your Last Due Bill", 250, 190);

            pdf.setFontType("normal");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text("Previous balanced", 250, 208);

            pdf.setFontType("bold");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text("$ " + $scope.playerBill.PreviousBalance, 630, 208);


            pdf.setFontType("bold");
            pdf.setFontSize(13);
            pdf.setTextColor(132, 119, 119);
            pdf.text("Your Current Bill", 250, 275);

            pdf.setFontType("normal");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text("License charges", 250, 293);

            pdf.setFontType("normal");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text("$ " + $scope.playerBill.LicenseCharge, 630, 293);

            pdf.setFontType("normal");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text("Taxes", 250, 311);

            pdf.setFontType("normal");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text("$ " + $scope.playerBill.TotalVat, 630, 311);


            pdf.setFontType("bold");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text("Current Balance", 250, 329);

            pdf.setFontType("bold");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text("$ " + $scope.playerBill.CurrentBalance, 630, 329);


            //pdf.setFontType("bold");
            //pdf.setFontSize(12);
            //pdf.setTextColor(100, 100, 100);
            //pdf.text("Total current charges", 250, 347);

            //pdf.setFontType("bold");
            //pdf.setFontSize(12);
            //pdf.setTextColor(100, 100, 100);
            //pdf.text("$ " + $scope.orgBill.CurrentBalance, 630, 347);

            //total summary


            pdf.setFontType("bold");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text("Adjustments", 250, 390);

            pdf.setFontType("bold");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text("$ " + $scope.playerBill.AdvanceAmount, 630, 390);


            pdf.setFontType("bold");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text("Total balance", 250, 405);

            pdf.setFontType("bold");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text("$ " + $scope.playerBill.TotalDueBalance, 630, 405);



            pdf.setFontType("bold");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text("Total balance due by", 250, 420);

            pdf.setFontType("bold");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text(moment.utc($scope.playerBill.DueDate).format("MMM DD, YYYY"), 630, 420);



            // powered by PPN

            var pLogo = globalImg.ppn64BaseLogo;
            //powered by
            pdf.setFontType("normal");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text("Powered by : : Peak Performance Network", 530, 530);

            pdf.addImage(pLogo, 'JPEG', 765, 508, 40, 40);





            pdf.save('MyBill.pdf');

        }
    }]);

    module.controller('PlayerLicenseMapCtrl', ['$scope', 'API', '$compile', '$location',
    function ($scope, API, $compile, $location) {

        $scope.activeOrgLicense = {};
        $scope.orgPlayerLicenseList = [];
        $scope.playerLicenseList = [];
        $scope.organizationList = [];
        $scope._licenseMap = {};

        var initLicenseMapModel = function () {
            $scope._licenseMap = {
                PlayerLicenseId: 0,
                OrganizationId: 0,
                Remarks: ""
            };
        }
        initLicenseMapModel();

        var getOrganizationList = function () {
            API.get("/Notification/GetCurrentUserOrgSubscriptions").then(function (data) {
                if (data.Data && data.Data.length) {
                    var items = data.Data;
                    $scope.organizationList = items.filter(function (item) { return (item.OrganizationId != null); });
                }
            });
        }
        getOrganizationList();

        var createPlayerLicenseMapGrid = function () {
            var html = '<div class="maingrid" id="orgPlayerLicenseMapGrid" options="orgPlayerLicenseMap_kOptions" kendo-grid="orgPlayerLicenseMapGrid" k-ng-delay="orgPlayerLicenseMap_kOptions.dataSource"></div>';

            var elem = $("#orgPlayerLicenseMapGridWrap");
            elem.html('').append(html);
            $compile(elem.contents())($scope);
        }

        $scope.reloadPlayerLicenseList = function () {
            $scope.playerLicenseMapGrid.dataSource.read();
        }
        
        $scope.savePlayerLicenseMap = function () {

            if (!$scope._licenseMap.PlayerLicenseId || !$scope._licenseMap.OrganizationId) {
                return;
            }

            API.post("/License/PlayerLicenseForOrgAdd", JSON.stringify($scope._licenseMap)).then(function (data) {
                $scope.$emit('ReloadPlayerLicenseList');
                global.slideModalShow('#playerLicenseSlider', '.page-header', 'S');
                initLicenseMapModel();
            });
        }

        $scope.$on('ViewPlayerLicenseMapList', function (event, licenseList) {
            try {
                $scope.playerLicenseList = licenseList;
                global.slideModalShow('#playerLicenseSlider', '.page-header', 'S');
            } catch (e) {
                console.log(e);
            }
        });

        $scope.playerLicenseSliderCompExp = function () {
            global.slideModalMinMax('#playerLicenseSlider', '.page-header', 'S');
        }

        $scope.playerLicenseSliderCloseBtn = function () {
            global.slideModalShow('#playerLicenseSlider', '.page-header', 'S');
        }

    }]);




})(angular.module('PlayerModuleSPA'));