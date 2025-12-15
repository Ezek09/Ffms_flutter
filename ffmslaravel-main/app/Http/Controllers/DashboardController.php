<?php

namespace App\Http\Controllers;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

class DashboardController extends Controller
{
    public function index(Request $request)
    {
        $pondId = $request->query('pond_id', 0);
        $year = $request->query('year', '');
        $month = $request->query('month', '');

        $data = [
            'summary' => $this->getSummary($pondId, $year, $month),
            'ponds' => $this->getPonds(),
            'filterOptions' => $this->getFilterOptions(),
            'monthlyHarvest' => $this->getMonthlyHarvest($pondId, $year),
            'yearlyHarvest' => $this->getYearlyHarvest($pondId),
            'fingerlingsProduction' => $this->getFingerlingsProduction($pondId, $year, $month),
        ];

        return response()->json($data);
    }

    private function getSummary($pondId, $year, $month)
    {
        $harvestQuery = DB::table('harvest_logs')->where('status','approved');
        $supplyQuery = DB::table('pond_supplies')->where('status','approved');
        $breederQuery = DB::table('breeder_stocking_logs');

        if($pondId){
            $harvestQuery->where('pond_id',$pondId);
            $supplyQuery->where('pond_id',$pondId);
            $breederQuery->where('pond_id',$pondId);
        }
        if($year){
            $harvestQuery->whereYear('created_at',$year);
            $supplyQuery->whereYear('created_at',$year);
            $breederQuery->whereYear('created_at',$year);
        }
        if($month){
            $monthNum = $this->getMonthNumber($month);
            if($monthNum){
                $harvestQuery->whereMonth('created_at',$monthNum);
                $supplyQuery->whereMonth('created_at',$monthNum);
                $breederQuery->whereMonth('created_at',$monthNum);
            }
        }

        $totalRevenue = $harvestQuery->sum('total_amount');
        $totalExpenses = $supplyQuery->sum(DB::raw('COALESCE(quantity,0)*COALESCE(unit_price,0)'));
        $totalHarvested = $harvestQuery->sum('fish_qty');

        $fingerlingsHarvested = $totalHarvested;
        if(Schema::hasColumn('harvest_logs','type')){
            $fingerlingsHarvested = (clone $harvestQuery)->where('type','fingerlings')->sum('fish_qty');
        }

        $totalBreeders = $breederQuery->where('action_type','stocking')
            ->sum(DB::raw('COALESCE(male_quantity,0)+COALESCE(female_quantity,0)'));

        $activePonds = $pondId ? 1 : DB::table('ponds')->count();

        return [
            'totalRevenue'=>round($totalRevenue,2),
            'totalExpenses'=>round($totalExpenses,2),
            'profit'=>round($totalRevenue-$totalExpenses,2),
            'profitMargin'=>$totalRevenue>0 ? round((($totalRevenue-$totalExpenses)/$totalRevenue)*100,2):0,
            'totalHarvested'=>(int)$totalHarvested,
            'fingerlingsHarvested'=>(int)$fingerlingsHarvested,
            'totalBreeders'=>(int)$totalBreeders,
            'activePonds'=>$activePonds,
        ];
    }

    private function getPonds()
    {
        return DB::table('ponds')->select('id','name','type')->get();
    }

    private function getFilterOptions()
    {
        $years = DB::table('harvest_logs')
            ->selectRaw('DISTINCT YEAR(created_at) as year')
            ->orderByDesc('year')
            ->pluck('year')->toArray();

        $months = ['January','February','March','April','May','June','July','August','September','October','November','December'];
        return ['years'=>$years,'months'=>$months];
    }

    private function getMonthlyHarvest($pondId,$year)
    {
        $currentYear = $year ?: date('Y');
        $harvests = DB::table('harvest_logs')
            ->select(DB::raw('MONTH(created_at) as month, SUM(fish_qty) as quantity'))
            ->where('status','approved')
            ->when($pondId, fn($q)=>$q->where('pond_id',$pondId))
            ->whereYear('created_at',$currentYear)
            ->groupBy(DB::raw('MONTH(created_at)'))
            ->get()->keyBy('month');

        $monthNames = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
        $data=[];
        for($i=1;$i<=12;$i++){
            $data[]=['month'=>$monthNames[$i-1],'quantity'=>$harvests->get($i)->quantity ?? 0];
        }
        return $data;
    }

    private function getYearlyHarvest($pondId)
    {
        $harvests = DB::table('harvest_logs')
            ->select(DB::raw('YEAR(created_at) as year, SUM(fish_qty) as quantity'))
            ->where('status','approved')
            ->when($pondId, fn($q)=>$q->where('pond_id',$pondId))
            ->groupBy(DB::raw('YEAR(created_at)'))
            ->orderBy('year')
            ->get();
        return $harvests->map(fn($h)=>['year'=>(string)$h->year,'quantity'=>$h->quantity])->toArray();
    }

    private function getFingerlingsProduction($pondId,$year,$month)
    {
        $breederQuery = DB::table('breeder_stocking_logs')
            ->where('action_type','stocking')
            ->when($pondId, fn($q)=>$q->where('pond_id',$pondId))
            ->when($year, fn($q)=>$q->whereYear('created_at',$year))
            ->when($month, fn($q)=>$q->whereMonth('created_at',$this->getMonthNumber($month)));

        $totalBreeders = $breederQuery->sum(DB::raw('COALESCE(male_quantity,0)+COALESCE(female_quantity,0)'));
        $maleCount = $breederQuery->sum('male_quantity') ?? 0;
        $femaleCount = $breederQuery->sum('female_quantity') ?? 0;

        $fingerlingsQuery = DB::table('harvest_logs')
            ->where('status','approved')
            ->when($pondId, fn($q)=>$q->where('pond_id',$pondId))
            ->when($year, fn($q)=>$q->whereYear('created_at',$year))
            ->when($month, fn($q)=>$q->whereMonth('created_at',$this->getMonthNumber($month)));

        if(Schema::hasColumn('harvest_logs','type')){
            $fingerlingsQuery->where('type','fingerlings');
        }

        $fingerlingsHarvested = $fingerlingsQuery->sum('fish_qty');
        $fingerlingsRevenue = $fingerlingsQuery->sum('total_amount');
        $efficiency = $totalBreeders>0 ? round($fingerlingsHarvested/$totalBreeders,2) : 0;

        $monthlyTrendQuery = DB::table('harvest_logs')
            ->select(DB::raw('DATE_FORMAT(created_at,"%Y-%m") as month, SUM(fish_qty) as quantity'))
            ->where('status','approved')
            ->when($pondId, fn($q)=>$q->where('pond_id',$pondId))
            ->when($year, fn($q)=>$q->whereYear('created_at',$year))
            ->when($month, fn($q)=>$q->whereMonth('created_at',$this->getMonthNumber($month)))
            ->groupBy(DB::raw('DATE_FORMAT(created_at,"%Y-%m")'))
            ->orderBy('month');

        if(Schema::hasColumn('harvest_logs','type')){
            $monthlyTrendQuery->where('type','fingerlings');
        }

        $monthlyTrend = $monthlyTrendQuery->get()->map(fn($row)=>['month'=>$row->month,'quantity'=>(int)$row->quantity])->toArray();

        return [
            'totalBreeders'=>(int)$totalBreeders,
            'maleCount'=>(int)$maleCount,
            'femaleCount'=>(int)$femaleCount,
            'fingerlingsHarvested'=>(int)$fingerlingsHarvested,
            'fingerlingsRevenue'=>round($fingerlingsRevenue,2),
            'productionEfficiency'=>$efficiency,
            'monthlyTrend'=>$monthlyTrend,
        ];
    }

    private function getMonthNumber($monthName){
        $months = [
            'January'=>1,'February'=>2,'March'=>3,'April'=>4,'May'=>5,'June'=>6,
            'July'=>7,'August'=>8,'September'=>9,'October'=>10,'November'=>11,'December'=>12
        ];
        return $months[$monthName] ?? null;
    }
}
